"""
CropShield AI - Model Training Script
MobileNetV2 Transfer Learning for crop disease classification (10 crops).

Usage:
    python train_model.py [--data_dir DATA_DIR] [--epochs EPOCHS] [--batch_size BATCH_SIZE]
"""

import os
import sys
import json
import argparse
from pathlib import Path

import numpy as np
import matplotlib
matplotlib.use('Agg')  # Non-interactive backend for Windows
import matplotlib.pyplot as plt

import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers
from tensorflow.keras.applications import MobileNetV2
from tensorflow.keras.callbacks import (
    ModelCheckpoint,
    EarlyStopping,
    ReduceLROnPlateau,
    TensorBoard,
)

# ============================================================
# CONFIGURATION
# ============================================================

BASE_DIR = Path(__file__).parent.parent
DEFAULT_DATA_DIR = BASE_DIR / "data"
DEFAULT_OUTPUT_DIR = BASE_DIR / "output"
DEFAULT_LOGS_DIR = BASE_DIR / "logs"

# Training hyperparameters
DEFAULT_IMAGE_SIZE = (224, 224)
DEFAULT_BATCH_SIZE = 32
DEFAULT_EPOCHS_HEAD = 10       # Phase 1: train classification head
DEFAULT_EPOCHS_FINETUNE = 15   # Phase 2: fine-tune top layers
DEFAULT_LEARNING_RATE_HEAD = 0.001
DEFAULT_LEARNING_RATE_FINETUNE = 0.0001
DEFAULT_DROPOUT_RATE = 0.3
DEFAULT_SEED = 42


def setup_gpu():
    """Configure GPU memory growth to avoid OOM errors."""
    gpus = tf.config.list_physical_devices('GPU')
    if gpus:
        try:
            for gpu in gpus:
                tf.config.experimental.set_memory_growth(gpu, True)
            print(f"GPU available: {len(gpus)} device(s)")
            for gpu in gpus:
                print(f"  - {gpu.name}")
        except RuntimeError as e:
            print(f"GPU config error: {e}")
    else:
        print("No GPU detected. Training on CPU (will be slow).")


def load_datasets(data_dir, image_size, batch_size, seed):
    """Load train, validation, and test datasets."""
    train_dir = data_dir / "train"
    val_dir = data_dir / "val"
    test_dir = data_dir / "test"

    if not train_dir.exists():
        raise FileNotFoundError(f"Training data not found at {train_dir}")

    # Data augmentation for training
    data_augmentation = keras.Sequential([
        layers.RandomFlip("horizontal_and_vertical"),
        layers.RandomRotation(0.2),
        layers.RandomZoom(0.2),
        layers.RandomBrightness(0.2),
        layers.RandomContrast(0.2),
    ], name="data_augmentation")

    # Load training dataset
    train_ds = keras.utils.image_dataset_from_directory(
        train_dir,
        image_size=image_size,
        batch_size=batch_size,
        label_mode='categorical',
        shuffle=True,
        seed=seed,
    )

    # Load validation dataset
    val_ds = keras.utils.image_dataset_from_directory(
        val_dir,
        image_size=image_size,
        batch_size=batch_size,
        label_mode='categorical',
        shuffle=False,
        seed=seed,
    )

    # Load test dataset
    test_ds = keras.utils.image_dataset_from_directory(
        test_dir,
        image_size=image_size,
        batch_size=batch_size,
        label_mode='categorical',
        shuffle=False,
        seed=seed,
    )

    # Get class names
    class_names = train_ds.class_names
    num_classes = len(class_names)

    print(f"\nDataset loaded:")
    print(f"  Classes: {num_classes}")
    print(f"  Class names: {class_names}")
    print(f"  Training batches: {train_ds.cardinality().numpy()}")
    print(f"  Validation batches: {val_ds.cardinality().numpy()}")
    print(f"  Test batches: {test_ds.cardinality().numpy()}")

    # Prefetch for performance
    AUTOTUNE = tf.data.AUTOTUNE
    train_ds = train_ds.cache().shuffle(1000).prefetch(AUTOTUNE)
    val_ds = val_ds.cache().prefetch(AUTOTUNE)
    test_ds = test_ds.cache().prefetch(AUTOTUNE)

    return train_ds, val_ds, test_ds, class_names, num_classes, data_augmentation


def build_model(num_classes, dropout_rate=0.3, image_size=(224, 224)):
    """Build MobileNetV2 model with custom classification head."""
    print("\nBuilding MobileNetV2 model...")

    # Load pretrained MobileNetV2 (without top classification layer)
    base_model = MobileNetV2(
        weights='imagenet',
        include_top=False,
        input_shape=(*image_size, 3),
    )

    # Freeze base model initially
    base_model.trainable = False

    # Build model
    model = keras.Sequential([
        # Input layer
        layers.InputLayer(input_shape=(*image_size, 3)),

        # Preprocessing: normalize to [-1, 1] (MobileNetV2 expects this)
        layers.Rescaling(1.0 / 127.5, offset=-1),

        # Base model
        base_model,

        # Classification head
        layers.GlobalAveragePooling2D(),
        layers.Dropout(dropout_rate),
        layers.Dense(256, activation='relu'),
        layers.Dropout(dropout_rate),
        layers.Dense(num_classes, activation='softmax'),
    ])

    print(f"Total parameters: {model.count_params():,}")
    print(f"Trainable parameters: {sum(p.numpy().size for p in model.trainable_weights):,}")

    return model, base_model


def compile_model(model, learning_rate):
    """Compile model with optimizer, loss, and metrics."""
    model.compile(
        optimizer=keras.optimizers.Adam(learning_rate=learning_rate),
        loss='categorical_crossentropy',
        metrics=['accuracy'],
    )


def train_phase1(model, train_ds, val_ds, epochs, output_dir, logs_dir):
    """Phase 1: Train only the classification head (base model frozen)."""
    print(f"\n{'='*60}")
    print(f"PHASE 1: Training classification head ({epochs} epochs)")
    print(f"{'='*60}")

    callbacks = [
        ModelCheckpoint(
            output_dir / "best_head_model.keras",
            monitor='val_accuracy',
            save_best_only=True,
            verbose=1,
        ),
        EarlyStopping(
            monitor='val_accuracy',
            patience=5,
            restore_best_weights=True,
            verbose=1,
        ),
        ReduceLROnPlateau(
            monitor='val_loss',
            factor=0.2,
            patience=3,
            min_lr=1e-7,
            verbose=1,
        ),
        TensorBoard(log_dir=str(logs_dir / "phase1")),
    ]

    history = model.fit(
        train_ds,
        validation_data=val_ds,
        epochs=epochs,
        callbacks=callbacks,
    )

    return history


def train_phase2(model, base_model, train_ds, val_ds, epochs, output_dir, logs_dir):
    """Phase 2: Fine-tune top layers of base model."""
    print(f"\n{'='*60}")
    print(f"PHASE 2: Fine-tuning top layers ({epochs} epochs)")
    print(f"{'='*60}")

    # Unfreeze top 30 layers of base model
    base_model.trainable = True
    for layer in base_model.layers[:-30]:
        layer.trainable = False

    # Recompile with lower learning rate
    compile_model(model, DEFAULT_LEARNING_RATE_FINETUNE)

    print(f"Trainable parameters after unfreezing: {sum(p.numpy().size for p in model.trainable_weights):,}")

    callbacks = [
        ModelCheckpoint(
            output_dir / "best_finetuned_model.keras",
            monitor='val_accuracy',
            save_best_only=True,
            verbose=1,
        ),
        EarlyStopping(
            monitor='val_accuracy',
            patience=7,
            restore_best_weights=True,
            verbose=1,
        ),
        ReduceLROnPlateau(
            monitor='val_loss',
            factor=0.2,
            patience=3,
            min_lr=1e-7,
            verbose=1,
        ),
        TensorBoard(log_dir=str(logs_dir / "phase2")),
    ]

    history = model.fit(
        train_ds,
        validation_data=val_ds,
        epochs=epochs,
        callbacks=callbacks,
    )

    return history


def evaluate_model(model, test_ds, class_names):
    """Evaluate model on test set."""
    print(f"\n{'='*60}")
    print("EVALUATION ON TEST SET")
    print(f"{'='*60}")

    results = model.evaluate(test_ds, verbose=1)
    print(f"\nTest Loss: {results[0]:.4f}")
    print(f"Test Accuracy: {results[1]:.4f} ({results[1]*100:.2f}%)")

    # Per-class accuracy
    predictions = model.predict(test_ds)
    y_true = np.concatenate([y for x, y in test_ds], axis=0)
    y_pred = np.argmax(predictions, axis=1)
    y_true_labels = np.argmax(y_true, axis=1)

    print(f"\nPer-class accuracy:")
    for i, class_name in enumerate(class_names):
        mask = y_true_labels == i
        if mask.sum() > 0:
            class_acc = (y_pred[mask] == i).mean()
            print(f"  {class_name:45s}: {class_acc*100:.1f}% ({mask.sum()} samples)")

    return results


def plot_training_history(history_phase1, history_phase2, output_dir):
    """Plot training curves."""
    fig, axes = plt.subplots(1, 2, figsize=(14, 5))

    # Combine histories
    acc = history_phase1.history['accuracy'] + history_phase2.history['accuracy']
    val_acc = history_phase1.history['val_accuracy'] + history_phase2.history['val_accuracy']
    loss = history_phase1.history['loss'] + history_phase2.history['loss']
    val_loss = history_phase1.history['val_loss'] + history_phase2.history['val_loss']

    epochs_range = range(1, len(acc) + 1)
    phase1_end = len(history_phase1.history['accuracy'])

    # Accuracy
    axes[0].plot(epochs_range, acc, 'b-', label='Training')
    axes[0].plot(epochs_range, val_acc, 'r-', label='Validation')
    axes[0].axvline(x=phase1_end, color='gray', linestyle='--', alpha=0.5, label='Phase 1 → 2')
    axes[0].set_title('Model Accuracy')
    axes[0].set_xlabel('Epoch')
    axes[0].set_ylabel('Accuracy')
    axes[0].legend()
    axes[0].grid(True, alpha=0.3)

    # Loss
    axes[1].plot(epochs_range, loss, 'b-', label='Training')
    axes[1].plot(epochs_range, val_loss, 'r-', label='Validation')
    axes[1].axvline(x=phase1_end, color='gray', linestyle='--', alpha=0.5, label='Phase 1 → 2')
    axes[1].set_title('Model Loss')
    axes[1].set_xlabel('Epoch')
    axes[1].set_ylabel('Loss')
    axes[1].legend()
    axes[1].grid(True, alpha=0.3)

    plt.tight_layout()
    plt.savefig(output_dir / "training_history.png", dpi=150, bbox_inches='tight')
    plt.close()
    print(f"\nTraining plot saved to: {output_dir / 'training_history.png'}")


def main():
    parser = argparse.ArgumentParser(description="Train CropShield AI model")
    parser.add_argument("--data_dir", type=str, default=str(DEFAULT_DATA_DIR))
    parser.add_argument("--output_dir", type=str, default=str(DEFAULT_OUTPUT_DIR))
    parser.add_argument("--logs_dir", type=str, default=str(DEFAULT_LOGS_DIR))
    parser.add_argument("--image_size", type=int, nargs=2, default=[224, 224])
    parser.add_argument("--batch_size", type=int, default=DEFAULT_BATCH_SIZE)
    parser.add_argument("--epochs_head", type=int, default=DEFAULT_EPOCHS_HEAD)
    parser.add_argument("--epochs_finetune", type=int, default=DEFAULT_EPOCHS_FINETUNE)
    parser.add_argument("--dropout", type=float, default=DEFAULT_DROPOUT_RATE)
    args = parser.parse_args()

    data_dir = Path(args.data_dir)
    output_dir = Path(args.output_dir)
    logs_dir = Path(args.logs_dir)
    image_size = tuple(args.image_size)

    # Create output directories
    output_dir.mkdir(parents=True, exist_ok=True)
    logs_dir.mkdir(parents=True, exist_ok=True)

    print("=" * 60)
    print("CropShield AI - Model Training")
    print("=" * 60)
    print(f"Data directory: {data_dir}")
    print(f"Output directory: {output_dir}")
    print(f"Image size: {image_size}")
    print(f"Batch size: {args.batch_size}")
    print(f"Phase 1 epochs: {args.epochs_head}")
    print(f"Phase 2 epochs: {args.epochs_finetune}")

    # Setup GPU
    setup_gpu()

    # Set seeds for reproducibility
    tf.random.set_seed(DEFAULT_SEED)
    np.random.seed(DEFAULT_SEED)

    # Load datasets
    train_ds, val_ds, test_ds, class_names, num_classes, augmentation = load_datasets(
        data_dir, image_size, args.batch_size, DEFAULT_SEED
    )

    # Build model
    model, base_model = build_model(num_classes, args.dropout, image_size)

    # Phase 1: Train classification head
    compile_model(model, DEFAULT_LEARNING_RATE_HEAD)
    history_phase1 = train_phase1(
        model, train_ds, val_ds, args.epochs_head, output_dir, logs_dir
    )

    # Phase 2: Fine-tune
    history_phase2 = train_phase2(
        model, base_model, train_ds, val_ds, args.epochs_finetune, output_dir, logs_dir
    )

    # Evaluate
    results = evaluate_model(model, test_ds, class_names)

    # Plot training history
    plot_training_history(history_phase1, history_phase2, output_dir)

    # Save final model
    final_model_path = output_dir / "crop_disease_model.keras"
    model.save(final_model_path)
    print(f"\nFinal model saved to: {final_model_path}")

    # Save model info
    model_info = {
        "model_name": "CropShield AI - Crop Disease Classifier",
        "architecture": "MobileNetV2 (transfer learning, ImageNet pretrained)",
        "input_shape": list(image_size) + [3],
        "num_classes": num_classes,
        "class_names": class_names,
        "training": {
            "phase1": {
                "epochs": args.epochs_head,
                "learning_rate": DEFAULT_LEARNING_RATE_HEAD,
                "description": "Train classification head (base frozen)",
            },
            "phase2": {
                "epochs": args.epochs_finetune,
                "learning_rate": DEFAULT_LEARNING_RATE_FINETUNE,
                "description": "Fine-tune top 30 layers",
            },
        },
        "test_accuracy": float(results[1]),
        "test_loss": float(results[0]),
        "preprocessing": {
            "resize": list(image_size),
            "normalization": "[-1, 1] (Rescaling 1/127.5, offset=-1)",
        },
    }

    with open(output_dir / "model_info.json", "w") as f:
        json.dump(model_info, f, indent=2)
    print(f"Model info saved to: {output_dir / 'model_info.json'}")

    # Save labels
    with open(output_dir / "labels.txt", "w") as f:
        for label in class_names:
            f.write(f"{label}\n")
    print(f"Labels saved to: {output_dir / 'labels.txt'}")

    print(f"\n{'='*60}")
    print("TRAINING COMPLETE")
    print(f"{'='*60}")
    print(f"Test Accuracy: {results[1]*100:.2f}%")
    print(f"Test Loss: {results[0]:.4f}")
    print(f"Output: {output_dir}")
    print(f"\nNext step: Run export_tflite.py to convert to TFLite format")


if __name__ == "__main__":
    main()
