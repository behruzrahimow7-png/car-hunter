#!/usr/bin/env python3
"""Evaluate the CAR HUNTER vehicle classifier on a user-supplied labeled image set.

Expected labels CSV columns: filename,label
The label must exactly match a class name in class_mapping.csv.
Images are read from --images-dir; nothing is uploaded by this script.
"""

from __future__ import annotations

import argparse
import csv
import json
from collections import defaultdict
from pathlib import Path

import numpy as np
import onnxruntime as ort
from PIL import Image


def read_class_mapping(path: Path) -> dict[int, str]:
    with path.open(encoding="utf-8-sig", newline="") as handle:
        rows = list(csv.reader(handle))
    if not rows:
        raise ValueError("Class mapping CSV is empty.")

    first = [cell.strip().lower() for cell in rows[0]]
    id_names = {"id", "class_id", "classid", "index", "class_index"}
    label_names = {"label", "class", "class_name", "classname", "name", "vehicle"}

    header = any(cell in id_names | label_names for cell in first)
    if header:
        names = first
        data = rows[1:]
        id_col = next((i for i, value in enumerate(names) if value in id_names), None)
        label_col = next((i for i, value in enumerate(names) if value in label_names), None)
    else:
        data = rows
        id_col = 0 if len(rows[0]) > 1 else None
        label_col = 1 if len(rows[0]) > 1 else 0

    mapping: dict[int, str] = {}
    for row_number, row in enumerate(data, start=2 if header else 1):
        if not row or not any(cell.strip() for cell in row):
            continue
        try:
            if id_col is None:
                class_id = len(mapping)
                label = row[label_col].strip()
            else:
                class_id = int(row[id_col].strip())
                if label_col is None:
                    label = " ".join(
                        cell.strip() for i, cell in enumerate(row) if i != id_col and cell.strip()
                    )
                else:
                    label = row[label_col].strip()
        except (IndexError, ValueError) as error:
            raise ValueError(f"Cannot parse class mapping row {row_number}: {row}") from error
        if not label:
            raise ValueError(f"Empty class label at mapping row {row_number}.")
        if class_id in mapping:
            raise ValueError(f"Duplicate class id {class_id} in mapping.")
        mapping[class_id] = label

    if not mapping:
        raise ValueError("No class labels were parsed from mapping CSV.")
    return mapping


def preprocess(image_path: Path) -> np.ndarray:
    with Image.open(image_path) as source:
        image = source.convert("RGB").resize((380, 380), Image.Resampling.BILINEAR)
        array = np.asarray(image, dtype=np.float32) / 255.0
    mean = np.asarray([0.485, 0.456, 0.406], dtype=np.float32)
    std = np.asarray([0.229, 0.224, 0.225], dtype=np.float32)
    array = (array - mean) / std
    return np.transpose(array, (2, 0, 1))[None, ...].astype(np.float32)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model", type=Path, required=True, help="Path to the self-contained ONNX model.")
    parser.add_argument("--mapping", type=Path, required=True, help="Path to class_mapping.csv.")
    parser.add_argument("--images-dir", type=Path, required=True, help="Directory containing labeled test images.")
    parser.add_argument("--labels-csv", type=Path, required=True, help="CSV with filename,label columns.")
    parser.add_argument("--output", type=Path, default=Path("build/evaluation_report.json"))
    args = parser.parse_args()

    mapping = read_class_mapping(args.mapping)
    session = ort.InferenceSession(str(args.model), providers=["CPUExecutionProvider"])
    input_name = session.get_inputs()[0].name
    output_size = session.get_outputs()[0].shape[-1]
    if output_size != len(mapping):
        raise SystemExit(
            f"Model has {output_size} outputs but mapping contains {len(mapping)} classes. "
            "Check the mapping format before evaluating."
        )

    total = top1 = top5 = 0
    per_class = defaultdict(lambda: {"count": 0, "top1": 0, "top5": 0})
    errors: list[dict[str, str]] = []

    with args.labels_csv.open(encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        if not reader.fieldnames or not {"filename", "label"}.issubset(reader.fieldnames):
            raise SystemExit("Labels CSV must contain exactly named columns: filename,label")
        for row in reader:
            filename, expected = row["filename"].strip(), row["label"].strip()
            image_path = args.images_dir / filename
            if not image_path.is_file():
                errors.append({"filename": filename, "error": "image_not_found"})
                continue
            try:
                tensor = preprocess(image_path)
                logits = session.run(None, {input_name: tensor})[0][0]
                indices = np.argsort(logits)[-5:][::-1].tolist()
                predicted = mapping.get(indices[0], f"<unknown:{indices[0]}>")
                top_labels = [mapping.get(index, f"<unknown:{index}>") for index in indices]
                is_top1 = predicted == expected
                is_top5 = expected in top_labels
                total += 1
                top1 += int(is_top1)
                top5 += int(is_top5)
                per_class[expected]["count"] += 1
                per_class[expected]["top1"] += int(is_top1)
                per_class[expected]["top5"] += int(is_top5)
            except Exception as error:  # Keep a report of corrupt/unreadable test files.
                errors.append({"filename": filename, "error": str(error)})

    if total == 0:
        raise SystemExit("No images were evaluated. Check paths and labels CSV.")

    report = {
        "model": str(args.model),
        "samples_evaluated": total,
        "top1_accuracy": top1 / total,
        "top5_accuracy": top5 / total,
        "per_class": {
            label: {
                "samples": values["count"],
                "top1_accuracy": values["top1"] / values["count"],
                "top5_accuracy": values["top5"] / values["count"],
            }
            for label, values in sorted(per_class.items())
        },
        "skipped_or_failed": errors,
        "note": "Evaluate on a representative held-out set. Do not use these metrics for scoring unless the dataset is independently verified.",
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(json.dumps({key: report[key] for key in ("samples_evaluated", "top1_accuracy", "top5_accuracy")}, indent=2))
    print(f"Full report: {args.output}")


if __name__ == "__main__":
    main()
