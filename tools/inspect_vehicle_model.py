#!/usr/bin/env python3
"""Audit the public Jordo23 ONNX vehicle classifier before any app integration."""

from __future__ import annotations

import csv
import io
import json
import urllib.request
from pathlib import Path

import onnxruntime as ort

BASE = "https://huggingface.co/Jordo23/vehicle-classifier/resolve/main/"
MODEL_URL = BASE + "vehicle_classifier.onnx"
MAPPING_URL = BASE + "class_mapping.csv"
MODEL_PATH = Path("/tmp/vehicle_classifier.onnx")


def download(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": "CAR-HUNTER-model-audit/1.0"})
    with urllib.request.urlopen(request, timeout=90) as response:
        return response.read()


def main() -> None:
    model_bytes = download(MODEL_URL)
    MODEL_PATH.write_bytes(model_bytes)
    mapping_bytes = download(MAPPING_URL)
    mapping_text = mapping_bytes.decode("utf-8-sig")
    rows = list(csv.reader(io.StringIO(mapping_text)))

    print(f"ONNX artifact size: {len(model_bytes):,} bytes")
    print(f"Class mapping rows (including header if present): {len(rows):,}")
    if len(model_bytes) < 100_000:
        raise SystemExit("FAIL: ONNX artifact is unexpectedly tiny; refusing mobile integration.")

    try:
        session = ort.InferenceSession(str(MODEL_PATH), providers=["CPUExecutionProvider"])
    except Exception as exc:
        raise SystemExit(f"FAIL: ONNX Runtime cannot load the exported model: {exc}") from exc

    inputs = [
        {"name": item.name, "shape": item.shape, "type": item.type}
        for item in session.get_inputs()
    ]
    outputs = [
        {"name": item.name, "shape": item.shape, "type": item.type}
        for item in session.get_outputs()
    ]
    print("Inputs:", json.dumps(inputs))
    print("Outputs:", json.dumps(outputs))

    if len(inputs) != 1 or len(outputs) < 1:
        raise SystemExit("FAIL: unexpected ONNX input/output count.")

    output_shape = outputs[0]["shape"]
    known_dims = [dimension for dimension in output_shape if isinstance(dimension, int)]
    if known_dims and 8949 not in known_dims:
        raise SystemExit(
            f"FAIL: expected a class dimension of 8949, got output shape {output_shape}."
        )

    if not any("380" in str(dimension) for dimension in inputs[0]["shape"]):
        raise SystemExit(
            f"REVIEW REQUIRED: model input does not visibly declare 380x380: {inputs[0]['shape']}"
        )

    print("PASS: ONNX Runtime loaded the model and its output shape is structurally plausible.")
    print("NOTE: this audit does not measure recognition accuracy or validate predictions on real cars.")


if __name__ == "__main__":
    main()
