#!/usr/bin/env python3
"""Re-export the published checkpoint as a self-contained ONNX model and verify it."""

from __future__ import annotations

import csv
import json
import urllib.request
from pathlib import Path

import numpy as np
import onnxruntime as ort
import timm
import torch

BASE = "https://huggingface.co/Jordo23/vehicle-classifier/resolve/main/"
CHECKPOINT_URL = BASE + "vehicle_classifier.pth"
MAPPING_URL = BASE + "class_mapping.csv"
OUTPUT = Path("build/vehicle_classifier_fixed.onnx")
NUM_CLASSES = 8949


def download(url: str, destination: Path) -> None:
    destination.parent.mkdir(parents=True, exist_ok=True)
    request = urllib.request.Request(url, headers={"User-Agent": "CAR-HUNTER-model-audit/1.0"})
    with urllib.request.urlopen(request, timeout=180) as response:
        with destination.open("wb") as output:
            while chunk := response.read(1024 * 1024):
                output.write(chunk)


def main() -> None:
    checkpoint_path = Path("build/vehicle_classifier.pth")
    mapping_path = Path("build/class_mapping.csv")
    download(CHECKPOINT_URL, checkpoint_path)
    download(MAPPING_URL, mapping_path)

    with mapping_path.open(encoding="utf-8-sig", newline="") as source:
        mapping_rows = list(csv.reader(source))
    print(f"Class mapping rows: {len(mapping_rows):,}")
    if len(mapping_rows) not in (NUM_CLASSES, NUM_CLASSES + 1, NUM_CLASSES + 2):
        raise SystemExit(f"Unexpected mapping size: {len(mapping_rows)}")

    checkpoint = torch.load(checkpoint_path, map_location="cpu", weights_only=True)
    if not isinstance(checkpoint, dict) or "model_state" not in checkpoint:
        raise SystemExit("Checkpoint does not contain the documented 'model_state' key.")

    model = timm.create_model("efficientnet_b4", pretrained=False, num_classes=NUM_CLASSES)
    model.load_state_dict(checkpoint["model_state"], strict=True)
    model.eval()

    sample = torch.zeros((1, 3, 380, 380), dtype=torch.float32)
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    torch.onnx.export(
        model, sample, str(OUTPUT), export_params=True,
        do_constant_folding=True, input_names=["input"], output_names=["output"],
        opset_version=17, dynamo=False, external_data=False,
    )

    if not OUTPUT.exists() or OUTPUT.stat().st_size < 10_000_000:
        raise SystemExit("Exported ONNX model is unexpectedly small.")

    session = ort.InferenceSession(str(OUTPUT), providers=["CPUExecutionProvider"])
    inputs, outputs = session.get_inputs(), session.get_outputs()
    print("Input:", json.dumps([{"name": x.name, "shape": x.shape, "type": x.type} for x in inputs]))
    print("Output:", json.dumps([{"name": x.name, "shape": x.shape, "type": x.type} for x in outputs]))
    if len(inputs) != 1 or len(outputs) != 1 or outputs[0].shape[-1] != NUM_CLASSES:
        raise SystemExit("Unexpected ONNX input/output signature.")

    result = session.run(None, {"input": np.zeros((1, 3, 380, 380), dtype=np.float32)})[0]
    if result.shape != (1, NUM_CLASSES) or not np.isfinite(result).all():
        raise SystemExit(f"Invalid inference output: {result.shape}")

    print(f"PASS: self-contained ONNX exported and executed ({OUTPUT.stat().st_size:,} bytes).")
    print("LIMIT: synthetic-input execution does not measure real-world recognition accuracy.")


if __name__ == "__main__":
    main()
