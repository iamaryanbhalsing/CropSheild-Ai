"""
CropShield AI - TFLite Export Script
Converts trained Keras model to quantized TFLite format for mobile deployment.

Usage:
    python export_tflite.py [--model_path MODEL_PATH] [--output_dir OUTPUT_DIR]
"""

import os
import json
import argparse
from pathlib import Path

import numpy as np
import tensorflow as tf

# ============================================================
# CONFIGURATION
# ============================================================

BASE_DIR = Path(__file__).parent.parent
DEFAULT_MODEL_PATH = BASE_DIR / "output" / "crop_disease_model.keras"
DEFAULT_OUTPUT_DIR = BASE_DIR / "output" / "tflite"
FLUTTER_ASSETS_DIR = Path(__file__).parent.parent.parent / "CropShield-AI-EndUser" / "CropShield-AI" / "cropshield_ai" / "assets" / "models"


def convert_to_tflite(model_path, output_dir, quantize=True, representative_data=None):
    """Convert Keras model to TFLite format."""

    print(f"Loading model from: {model_path}")
    model = tf.keras.models.load_model(model_path)

    # Convert to TFLite
    converter = tf.lite.TFLiteConverter.from_keras_model(model)

    if quantize:
        print("Applying dynamic range quantization...")
        converter.optimizations = [tf.lite.Optimize.DEFAULT]

        # Full integer quantization requires representative data
        if representative_data:
            print("Applying full integer quantization with representative data...")
            converter.representative_dataset = representative_data
            converter.target_spec.supported_types = [tf.int8]
        else:
            print("Using dynamic range quantization (weights quantized, activations float)")

    tflite_model = converter.convert()

    # Save TFLite model
    output_path = output_dir / "crop_disease_model.tflite"
    with open(output_path, 'wb') as f:
        f.write(tflite_model)

    size_mb = len(tflite_model) / (1024 * 1024)
    print(f"TFLite model saved to: {output_path}")
    print(f"Model size: {size_mb:.2f} MB")

    return tflite_model, output_path


def validate_tflite_model(tflite_path, labels_path, test_images=None):
    """Validate the TFLite model loads and runs correctly."""
    print(f"\nValidating TFLite model: {tflite_path}")

    # Load model
    interpreter = tf.lite.Interpreter(model_path=str(tflite_path))
    interpreter.allocate_tensors()

    # Get input/output details
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()

    print(f"Input shape: {input_details[0]['shape']}")
    print(f"Input dtype: {input_details[0]['dtype']}")
    print(f"Output shape: {output_details[0]['shape']}")
    print(f"Output dtype: {output_details[0]['dtype']}")

    # Load labels
    with open(labels_path, 'r') as f:
        labels = [line.strip() for line in f.readlines()]

    print(f"Number of labels: {len(labels)}")

    # Test with random input
    input_shape = input_details[0]['shape']
    random_input = np.random.random(input_shape).astype(np.float32)
    interpreter.set_tensor(input_details[0]['index'], random_input)
    interpreter.invoke()
    output = interpreter.get_tensor(output_details[0]['index'])

    print(f"Random input output shape: {output.shape}")
    print(f"Predicted class: {labels[np.argmax(output[0])]}")
    print(f"Confidence: {np.max(output[0]):.4f}")

    return True


def copy_to_flutter(tflite_path, labels_path, flutter_assets_dir):
    """Copy model and labels to Flutter assets directory."""
    flutter_assets_dir.mkdir(parents=True, exist_ok=True)

    # Copy TFLite model
    dest_model = flutter_assets_dir / "crop_disease_model.tflite"
    import shutil
    shutil.copy2(tflite_path, dest_model)
    print(f"Copied model to: {dest_model}")

    # Copy labels
    dest_labels = flutter_assets_dir / "labels.txt"
    shutil.copy2(labels_path, dest_labels)
    print(f"Copied labels to: {dest_labels}")

    return dest_model, dest_labels


def main():
    parser = argparse.ArgumentParser(description="Export model to TFLite")
    parser.add_argument("--model_path", type=str, default=str(DEFAULT_MODEL_PATH))
    parser.add_argument("--output_dir", type=str, default=str(DEFAULT_OUTPUT_DIR))
    parser.add_argument("--labels", type=str, default=None, help="Path to labels.txt")
    parser.add_argument("--no_quantize", action="store_true", help="Skip quantization")
    parser.add_argument("--copy_to_flutter", action="store_true", help="Copy to Flutter assets")
    args = parser.parse_args()

    model_path = Path(args.model_path)
    output_dir = Path(args.output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    if not model_path.exists():
        print(f"ERROR: Model not found at {model_path}")
        print("Run train_model.py first.")
        return

    print("=" * 60)
    print("CropShield AI - TFLite Export")
    print("=" * 60)

    # Convert to TFLite
    tflite_model, tflite_path = convert_to_tflite(
        model_path,
        output_dir,
        quantize=not args.no_quantize,
    )

    # Find labels file
    labels_path = Path(args.labels) if args.labels else model_path.parent / "labels.txt"
    if not labels_path.exists():
        labels_path = output_dir / "labels.txt"

    # Save labels to output dir if not already there
    if labels_path.exists() and labels_path != output_dir / "labels.txt":
        import shutil
        shutil.copy2(labels_path, output_dir / "labels.txt")
        labels_path = output_dir / "labels.txt"

    # Validate
    if labels_path.exists():
        validate_tflite_model(tflite_path, labels_path)
    else:
        print(f"WARNING: Labels file not found at {labels_path}")

    # Copy to Flutter
    if args.copy_to_flutter:
        print(f"\nCopying to Flutter assets: {FLUTTER_ASSETS_DIR}")
        copy_to_flutter(tflite_path, labels_path, FLUTTER_ASSETS_DIR)

    print(f"\n{'='*60}")
    print("EXPORT COMPLETE")
    print(f"{'='*60}")
    print(f"TFLite model: {tflite_path}")
    print(f"Labels: {labels_path}")
    print(f"\nTo use in Flutter:")
    print(f"  1. Place crop_disease_model.tflite in assets/models/")
    print(f"  2. Place labels.txt in assets/models/")
    print(f"  3. Update pubspec.yaml if needed")
    print(f"  4. Run: flutter pub get")


if __name__ == "__main__":
    main()
