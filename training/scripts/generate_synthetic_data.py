"""
CropShield AI - Synthetic Dataset Generator
Generates synthetic plant leaf images for pipeline testing.
Replace with real datasets before final training.

Usage:
    python generate_synthetic_data.py
"""

import os
import random
import numpy as np
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

try:
    from tqdm import tqdm
except ImportError:
    def tqdm(iterable, **kwargs):
        return iterable

BASE_DIR = Path(__file__).parent.parent
DATA_DIR = BASE_DIR / "data"

# 10 crops x disease classes (matches labels from download_dataset.py)
CROP_DISEASES = {
    "rice": ["rice_bacterial_blight", "rice_leaf_blast", "rice_brown_spot", "rice_sheath_blight", "rice_healthy"],
    "wheat": ["wheat_brown_rust", "wheat_powdery_mildew", "wheat_septoria", "wheat_healthy"],
    "tomato": ["tomato_bacterial_spot", "tomato_early_blight", "tomato_late_blight", "tomato_leaf_mold", "tomato_healthy"],
    "potato": ["potato_early_blight", "potato_late_blight", "potato_healthy"],
    "maize": ["maize_common_rust", "maize_northern_leaf_blight", "maize_healthy"],
    "cotton": ["cotton_bacterial_blight", "cotton_fusarium_wilt", "cotton_healthy"],
    "chilli": ["chilli_bacterial_spot", "chilli_anthracnose", "chilli_healthy"],
    "sugarcane": ["sugarcane_red_rot", "sugarcane_smut", "sugarcane_healthy"],
    "orange": ["orange_canker", "orange_greening", "orange_black_spot", "orange_healthy"],
    "pomegranate": ["pomegranate_bacterial_blight", "pomegranate_anthracnose", "pomegranate_healthy"],
}

# Synthetic image colors (base leaf color + disease color overlays)
LEAF_COLORS = {
    "rice": (34, 139, 34),
    "wheat": (107, 142, 35),
    "tomato": (34, 120, 34),
    "potato": (46, 125, 50),
    "maize": (76, 153, 0),
    "cotton": (56, 142, 60),
    "chilli": (40, 120, 40),
    "sugarcane": (50, 135, 50),
    "orange": (60, 140, 30),
    "pomegranate": (45, 130, 35),
}

DISEASE_COLORS = {
    "blight": [(139, 69, 19), (160, 82, 45)],
    "rust": [(205, 92, 0), (210, 105, 30)],
    "spot": [(128, 0, 0), (165, 42, 42)],
    "rot": [(100, 20, 20), (139, 0, 0)],
    "mildew": [(220, 220, 220), (200, 200, 200)],
    "healthy": [(34, 139, 34)],
}

IMAGES_PER_CLASS = 100
IMG_SIZE = 224


def get_disease_color(disease_name):
    for key, colors in DISEASE_COLORS.items():
        if key in disease_name.lower():
            return random.choice(colors)
    return (139, 90, 43)


def generate_leaf_image(crop, disease_name, size=IMG_SIZE):
    """Generate a synthetic leaf-like image with disease markers."""
    base_color = LEAF_COLORS.get(crop, (50, 130, 50))
    img = Image.new("RGB", (size, size), (240, 240, 230))
    draw = ImageDraw.Draw(img)

    # Draw a leaf-like shape (ellipse)
    leaf_color = tuple(c + random.randint(-15, 15) for c in base_color)
    margin = 20
    draw.ellipse([margin, margin, size - margin, size - margin], fill=leaf_color)

    # Draw leaf vein
    vein_color = tuple(max(0, c - 30) for c in base_color)
    draw.line([(size // 2, margin), (size // 2, size - margin)], fill=vein_color, width=2)

    # Add disease symptoms
    if "healthy" not in disease_name:
        disease_color = get_disease_color(disease_name)
        num_spots = random.randint(3, 8)
        for _ in range(num_spots):
            spot_size = random.randint(8, 30)
            x = random.randint(margin + 10, size - margin - 10)
            y = random.randint(margin + 10, size - margin - 10)
            draw.ellipse(
                [x - spot_size, y - spot_size, x + spot_size, y + spot_size],
                fill=disease_color,
            )

    # Apply slight blur for realism
    img = img.filter(ImageFilter.GaussianBlur(radius=1))

    # Add random noise
    arr = np.array(img).astype(np.int16)
    noise = np.random.randint(-10, 10, arr.shape)
    arr = np.clip(arr + noise, 0, 255).astype(np.uint8)
    img = Image.fromarray(arr)

    return img


def main():
    print("=" * 60)
    print("CropShield AI - Synthetic Dataset Generator")
    print("=" * 60)
    print(f"Generating {IMAGES_PER_CLASS} images per class")
    print(f"Crops: {len(CROP_DISEASES)}")

    total_classes = sum(len(v) for v in CROP_DISEASES.values())
    total_images = total_classes * IMAGES_PER_CLASS
    print(f"Total classes: {total_classes}")
    print(f"Total images: {total_images}")
    print(f"Image size: {IMG_SIZE}x{IMG_SIZE}")
    print()

    # Clean existing data
    for split in ["train", "val", "test"]:
        split_dir = DATA_DIR / split
        if split_dir.exists():
            import shutil
            shutil.rmtree(split_dir)
            print(f"Cleaned {split_dir}")

    random.seed(42)
    np.random.seed(42)

    counts = {"train": 0, "val": 0, "test": 0}

    for crop, diseases in tqdm(CROP_DISEASES.items(), desc="Crops"):
        for disease in diseases:
            # Generate all images for this class
            images = []
            for i in range(IMAGES_PER_CLASS):
                img = generate_leaf_image(crop, disease)
                images.append(img)

            # Split: 70 train, 20 val, 10 test
            random.shuffle(images)
            n_train = int(IMAGES_PER_CLASS * 0.7)
            n_val = int(IMAGES_PER_CLASS * 0.2)

            splits = {
                "train": images[:n_train],
                "val": images[n_train:n_train + n_val],
                "test": images[n_train + n_val:],
            }

            for split, split_images in splits.items():
                class_dir = DATA_DIR / split / disease
                class_dir.mkdir(parents=True, exist_ok=True)
                for j, img in enumerate(split_images):
                    img.save(class_dir / f"{disease}_{j:04d}.jpg", "JPEG", quality=85)
                    counts[split] += 1

    # Save labels.txt
    all_classes = sorted([d for diseases in CROP_DISEASES.values() for d in diseases])
    labels_path = DATA_DIR / "labels.txt"
    with open(labels_path, "w") as f:
        for label in all_classes:
            f.write(f"{label}\n")

    # Save dataset info
    import json
    info = {
        "description": "CropShield AI Synthetic Dataset (for pipeline testing)",
        "total_images": total_images,
        "num_classes": total_classes,
        "image_size": IMG_SIZE,
        "splits": counts,
        "crops": list(CROP_DISEASES.keys()),
        "classes": all_classes,
    }
    with open(DATA_DIR / "dataset_info.json", "w") as f:
        json.dump(info, f, indent=2)

    print(f"\n{'=' * 60}")
    print("SYNTHETIC DATASET GENERATED")
    print(f"{'=' * 60}")
    print(f"Train: {counts['train']} images")
    print(f"Val:   {counts['val']} images")
    print(f"Test:  {counts['test']} images")
    print(f"Labels: {labels_path}")
    print(f"\nNext: Run train_model.py")


if __name__ == "__main__":
    main()
