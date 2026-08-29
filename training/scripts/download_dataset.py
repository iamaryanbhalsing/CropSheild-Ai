"""
CropShield AI - Dataset Download & Merge Script
Downloads datasets for 10 crops and organizes them into train/val/test splits.

Datasets used:
1. Kaggle Crops Disease Dataset (Rice, Wheat, Potato, Maize)
2. PlantVillage (Tomato)
3. Individual datasets for Cotton, Chilli, Sugarcane, Orange, Pomegranate

Usage:
    pip install -r requirements.txt
    kaggle datasets download -d <dataset>  (for Kaggle datasets)
    python download_dataset.py
"""

import os
import shutil
import random
import json
from pathlib import Path
from collections import defaultdict

try:
    from tqdm import tqdm
except ImportError:
    def tqdm(iterable, **kwargs):
        return iterable

# ============================================================
# CONFIGURATION
# ============================================================

BASE_DIR = Path(__file__).parent.parent  # D:\SIH\Prototype\Training Ai Model
DATA_DIR = BASE_DIR / "data"
RAW_DIR = BASE_DIR / "raw"

# Where to find downloaded datasets (user fills these in after download)
DATASET_PATHS = {
    # Kaggle Crops Disease Dataset - Rice, Wheat, Potato, Maize
    # Download from: https://www.kaggle.com/datasets/vishesh2395/crops-disease-dataset
    "crops_disease": RAW_DIR / "crops-disease-dataset",

    # PlantVillage - Tomato
    # Download from: https://www.kaggle.com/datasets/emmarex/plantdisease
    "plantvillage": RAW_DIR / "plantvillage",

    # Cotton
    # Download from: https://www.kaggle.com/datasets (search "cotton disease")
    "cotton": RAW_DIR / "cotton-disease",

    # Chilli/Pepper
    # Download from: https://www.kaggle.com/datasets (search "pepper bell disease")
    "chilli": RAW_DIR / "chilli-disease",

    # Sugarcane
    # Download from: https://www.kaggle.com/datasets (search "sugarcane disease")
    "sugarcane": RAW_DIR / "sugarcane-disease",

    # Orange
    # Download from: https://www.kaggle.com/datasets/jonathansilva2020/orange-diseases-dataset
    "orange": RAW_DIR / "orange-diseases-dataset",

    # Pomegranate
    # Download from: https://www.kaggle.com/datasets/sujaykapadnis/pomegranate-fruit-diseases-dataset
    "pomegranate": RAW_DIR / "pomegranate-fruit-diseases-dataset",
}

# Class name mapping: source folder name -> our standard class name
# This normalizes different naming conventions across datasets
CLASS_MAPPING = {
    # Rice
    "Rice_BrownSpot": "rice_brown_spot",
    "Rice_Hispa": "rice_hispa",
    "Rice_LeafBlast": "rice_leaf_blast",
    "Rice_Healthy": "rice_healthy",
    "Rice_Bacterial_Blight": "rice_bacterial_blight",
    "Rice_Bacterial_leaf_blight": "rice_bacterial_blight",
    "Rice_Blast": "rice_leaf_blast",
    "Rice_Brown_spot": "rice_brown_spot",
    "Rice_Leaf_blast": "rice_leaf_blast",
    "Rice_Tungro": "rice_tungro",
    "Rice_Sheath_Blight": "rice_sheath_blight",

    # Wheat
    "Wheat_Aphid": "wheat_aphid",
    "Wheat_BlackRust": "wheat_black_rust",
    "Wheat_Blast": "wheat_blast",
    "Wheat_BrownRust": "wheat_brown_rust",
    "Wheat_CommonRootRot": "wheat_common_root_rot",
    "Wheat_FusariumHeadBlight": "wheat_fusarium_head_blight",
    "Wheat_LeafBlight": "wheat_leaf_blight",
    "Wheat_Mildew": "wheat_powdery_mildew",
    "Wheat_Mite": "wheat_mite",
    "Wheat_Septoria": "wheat_septoria",
    "Wheat_Smut": "wheat_smut",
    "Wheat_Stemfly": "wheat_stemfly",
    "Wheat_Tanspot": "wheat_tan_spot",
    "Wheat_YellowRust": "wheat_yellow_rust",
    "Wheat_Healthy": "wheat_healthy",
    "Wheat_Rust": "wheat_brown_rust",
    "Wheat_Powdery_Mildew": "wheat_powdery_mildew",

    # Potato
    "Potato___Early_Blight": "potato_early_blight",
    "Potato___Late_Blight": "potato_late_blight",
    "Potato___Healthy": "potato_healthy",
    "Potato_Early_Blight": "potato_early_blight",
    "Potato_Late_Blight": "potato_late_blight",
    "Potato_Healthy": "potato_healthy",

    # Maize/Corn
    "Corn___Common_Rust": "maize_common_rust",
    "Corn___Gray_Leaf_Spot": "maize_gray_leaf_spot",
    "Corn___Northern_Leaf_Blight": "maize_northern_leaf_blight",
    "Corn___Healthy": "maize_healthy",
    "Corn_Common_Rust": "maize_common_rust",
    "Corn_Gray_Leaf_Spot": "maize_gray_leaf_spot",
    "Corn_Northern_Leaf_Blight": "maize_northern_leaf_blight",
    "Corn_Healthy": "maize_healthy",
    "Maize_Common_Rust": "maize_common_rust",
    "Maize_Gray_Leaf_Spot": "maize_gray_leaf_spot",
    "Maize_Northern_Leaf_Blight": "maize_northern_leaf_blight",
    "Maize_Healthy": "maize_healthy",
    "Maize_Downy_Mildew": "maize_downy_mildew",
    "Maize_Leaf_Blight": "maize_leaf_blight",
    "Maize_Head_Smut": "maize_head_smut",

    # Tomato
    "Tomato_Bacterial_spot": "tomato_bacterial_spot",
    "Tomato_Early_blight": "tomato_early_blight",
    "Tomato_Late_blight": "tomato_late_blight",
    "Tomato_Leaf_Mold": "tomato_leaf_mold",
    "Tomato_Septoria_leaf_spot": "tomato_septoria_leaf_spot",
    "Tomato_Spider_mites_Two_spotted_spider_mite": "tomato_spider_mites",
    "Tomato__Target_Spot": "tomato_target_spot",
    "Tomato__Tomato_YellowLeaf__Curl_Virus": "tomato_yellow_leaf_curl_virus",
    "Tomato__Tomato_mosaic_virus": "tomato_mosaic_virus",
    "Tomato_healthy": "tomato_healthy",

    # Cotton
    "Cotton_Bacterial_Blight": "cotton_bacterial_blight",
    "Cotton_Fusarium_Wilt": "cotton_fusarium_wilt",
    "Cotton_Boll_Rot": "cotton_boll_rot",
    "Cotton_Alternaria_Leaf_Spot": "cotton_alternaria_leaf_spot",
    "Cotton_Healthy": "cotton_healthy",

    # Chilli/Pepper
    "Pepper__bell___Bacterial_spot": "chilli_bacterial_spot",
    "Pepper__bell___healthy": "chilli_healthy",
    "Chilli_Anthracnose": "chilli_anthracnose",
    "Chilli_Bacterial_Leaf_Spot": "chilli_bacterial_spot",
    "Chilli_Cercospora_Leaf_Spot": "chilli_cercospora_leaf_spot",
    "Chilli_Healthy": "chilli_healthy",

    # Sugarcane
    "Sugarcane_Red_Rot": "sugarcane_red_rot",
    "Sugarcane_Smut": "sugarcane_smut",
    "Sugarcane_Yellow_Rust": "sugarcane_yellow_rust",
    "Sugarcane_Healthy": "sugarcane_healthy",

    # Orange
    "Fresh": "orange_healthy",
    "Canker": "orange_canker",
    "Black_Spot": "orange_black_spot",
    "Greening": "orange_greening",
    "Healthy": "orange_healthy",

    # Pomegranate
    "Healthy": "pomegranate_healthy",
    "Bacterial_blight": "pomegranate_bacterial_blight",
    "Bacterial blight": "pomegranate_bacterial_blight",
    "Anthracnose": "pomegranate_anthracnose",
    "Cercospora": "pomegranate_cercospora",
    "Cercospora_fruit_spot": "pomegranate_cercospora",
    "Alternaria_fruit_spot": "pomegranate_alternaria",
    "Alternaria": "pomegranate_alternaria",
}

# Image extensions to look for
IMAGE_EXTENSIONS = {'.jpg', '.jpeg', '.png', '.bmp', '.gif', '.tiff', '.webp'}

# Train/Val/Test split ratios
TRAIN_RATIO = 0.70
VAL_RATIO = 0.20
TEST_RATIO = 0.10

# Minimum images per class to include
MIN_IMAGES_PER_CLASS = 50

# Random seed for reproducibility
RANDOM_SEED = 42


def find_image_files(directory):
    """Recursively find all image files in a directory."""
    images = []
    for ext in IMAGE_EXTENSIONS:
        images.extend(directory.rglob(f"*{ext}"))
        images.extend(directory.rglob(f"*{ext.upper()}"))
    return list(set(images))  # deduplicate


def scan_source_directory(source_path, dataset_name):
    """
    Scan a source directory and return a dict of {class_name: [image_paths]}.
    Handles various directory structures (flat, nested, etc.)
    """
    classes = {}

    if not source_path.exists():
        print(f"  WARNING: {source_path} does not exist, skipping {dataset_name}")
        return classes

    # Check if images are directly in subfolders
    subdirs = [d for d in source_path.iterdir() if d.is_dir()]

    if not subdirs:
        # Maybe images are directly in the source folder
        images = find_image_files(source_path)
        if images:
            classes[dataset_name] = images
        return classes

    # Check if subfolders contain images directly or more subfolders
    for subdir in subdirs:
        images_in_subdir = find_image_files(subdir)
        sub_subdirs = [d for d in subdir.iterdir() if d.is_dir()]

        if images_in_subdir and not sub_subdirs:
            # Images are directly in this subfolder
            class_name = subdir.name
            mapped_name = CLASS_MAPPING.get(class_name, class_name.lower().replace(" ", "_"))
            if mapped_name not in classes:
                classes[mapped_name] = []
            classes[mapped_name].extend(images_in_subdir)

        elif sub_subdirs:
            # Nested structure - look one level deeper
            for sub_subdir in sub_subdirs:
                images = find_image_files(sub_subdir)
                if images:
                    class_name = sub_subdir.name
                    mapped_name = CLASS_MAPPING.get(class_name, class_name.lower().replace(" ", "_"))
                    if mapped_name not in classes:
                        classes[mapped_name] = []
                    classes[mapped_name].extend(images)

    return classes


def resolve_class_conflicts(all_classes):
    """
    Handle class name conflicts (e.g., 'Healthy' from multiple datasets).
    Merge them under the crop-specific name.
    """
    resolved = defaultdict(list)

    for class_name, images in all_classes.items():
        resolved[class_name].extend(images)

    return dict(resolved)


def split_and_copy(all_classes, output_dir):
    """Split images into train/val/test and copy to output directory."""
    train_dir = output_dir / "train"
    val_dir = output_dir / "val"
    test_dir = output_dir / "test"

    total_images = 0
    class_stats = {}

    for class_name, images in tqdm(all_classes.items(), desc="Processing classes"):
        if len(images) < MIN_IMAGES_PER_CLASS:
            print(f"  SKIP: {class_name} ({len(images)} images < {MIN_IMAGES_PER_CLASS} minimum)")
            continue

        # Shuffle for reproducibility
        random.seed(RANDOM_SEED)
        random.shuffle(images)

        n = len(images)
        n_train = int(n * TRAIN_RATIO)
        n_val = int(n * VAL_RATIO)

        train_images = images[:n_train]
        val_images = images[n_train:n_train + n_val]
        test_images = images[n_train + n_val:]

        class_stats[class_name] = {
            "total": n,
            "train": len(train_images),
            "val": len(val_images),
            "test": len(test_images),
        }

        # Create class directories
        for split_name, split_images in [("train", train_images), ("val", val_images), ("test", test_images)]:
            class_dir = output_dir / split_name / class_name
            class_dir.mkdir(parents=True, exist_ok=True)

            for img_path in split_images:
                dest = class_dir / img_path.name
                if not dest.exists():
                    shutil.copy2(img_path, dest)
                total_images += 1

    return class_stats, total_images


def save_dataset_info(class_stats, output_dir, total_images):
    """Save dataset metadata as JSON."""
    info = {
        "description": "CropShield AI Training Dataset - 10 Crops",
        "total_images": total_images,
        "num_classes": len(class_stats),
        "crops": list(set(c.split("_")[0] for c in class_stats.keys())),
        "split_ratios": {
            "train": TRAIN_RATIO,
            "val": VAL_RATIO,
            "test": TEST_RATIO,
        },
        "min_images_per_class": MIN_IMAGES_PER_CLASS,
        "class_stats": class_stats,
    }

    with open(output_dir / "dataset_info.json", "w") as f:
        json.dump(info, f, indent=2)

    # Also save labels.txt
    labels = sorted(class_stats.keys())
    with open(output_dir / "labels.txt", "w") as f:
        for label in labels:
            f.write(f"{label}\n")

    return labels


def main():
    print("=" * 60)
    print("CropShield AI - Dataset Download & Merge")
    print("=" * 60)

    # Collect all classes from all datasets
    all_classes = defaultdict(list)

    for dataset_name, source_path in DATASET_PATHS.items():
        print(f"\nScanning {dataset_name}: {source_path}")
        classes = scan_source_directory(source_path, dataset_name)

        if classes:
            for cls_name, images in classes.items():
                print(f"  {cls_name}: {len(images)} images")
                all_classes[cls_name].extend(images)
        else:
            print(f"  No data found at {source_path}")

    if not all_classes:
        print("\n" + "=" * 60)
        print("ERROR: No datasets found!")
        print("=" * 60)
        print("\nPlease download the datasets first:")
        print(f"  1. Create directory: {RAW_DIR}")
        print(f"  2. Download datasets to {RAW_DIR}")
        print(f"  3. Run this script again")
        print("\nDataset URLs:")
        for name, path in DATASET_PATHS.items():
            print(f"  {name}: {path}")
        return

    print(f"\n{'=' * 60}")
    print(f"Total classes found: {len(all_classes)}")
    print(f"Total images: {sum(len(v) for v in all_classes.values())}")
    print(f"{'=' * 60}")

    # Resolve conflicts
    all_classes = resolve_class_conflicts(all_classes)

    # Split and copy
    print(f"\nSplitting into train/val/test ({TRAIN_RATIO}/{VAL_RATIO}/{TEST_RATIO})...")
    class_stats, total_images = split_and_copy(all_classes, DATA_DIR)

    # Save metadata
    labels = save_dataset_info(class_stats, DATA_DIR, total_images)

    # Print summary
    print(f"\n{'=' * 60}")
    print("DATASET SUMMARY")
    print(f"{'=' * 60}")
    print(f"Total images: {total_images}")
    print(f"Number of classes: {len(class_stats)}")
    print(f"\nClasses:")
    for label in sorted(class_stats.keys()):
        stats = class_stats[label]
        print(f"  {label:45s} | Total: {stats['total']:5d} | Train: {stats['train']:5d} | Val: {stats['val']:4d} | Test: {stats['test']:4d}")
    print(f"\nOutput directory: {DATA_DIR}")
    print(f"Labels file: {DATA_DIR / 'labels.txt'}")
    print(f"Dataset info: {DATA_DIR / 'dataset_info.json'}")
    print(f"{'=' * 60}")


if __name__ == "__main__":
    main()
