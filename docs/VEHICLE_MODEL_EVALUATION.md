# Vehicle Recognition Model Evaluation

Updated: 2026-12-17

## Decision

Do not integrate a vehicle classifier into the scoring path yet. The permissively licensed candidate is useful for experimentation, but its documented accuracy is not enough for automatic points and its published ONNX export is currently broken as a standalone file.

## Candidate A: Jordo23/vehicle-classifier

- Model: EfficientNet-B4.
- Task: make, model and year classification.
- Taxonomy: 8,949 make/model/year classes.
- Input: 380 × 380 RGB.
- License: MIT; the model card explicitly permits personal and commercial use.
- Reported performance: approximately 50% top-1 and 75–80% top-5.
- Published files: 135 MB PyTorch checkpoint, approximately 927 KB ONNX file, and class mapping CSV.

Sources:
- https://huggingface.co/Jordo23/vehicle-classifier
- https://huggingface.co/Jordo23/vehicle-classifier/discussions/1

### Confirmed ONNX issue

The first automated ONNX audit downloaded the published ONNX file and mapping. ONNX Runtime failed to load the graph because it references a missing external tensor-data file:

`vehicle_classifier_20251213_172519.onnx.data`

The model repository's discussion documents the same missing external-data problem and suggests re-exporting from the PyTorch checkpoint with weights embedded in the ONNX file.

### Risks

1. The model card reports only about 50% top-1 accuracy. That is not reliable enough to award rarity-based points automatically.
2. Performance may degrade for unusual angles, occlusion, rare/old vehicles and modified cars.
3. The ONNX export cannot currently be used as a standalone model because its external weight file is missing.
4. The training dataset VMMRdb may have weak coverage of newer models and regional vehicle variants.

### Current technical action

The repository contains a conversion audit that downloads the documented PyTorch checkpoint, loads only its tensor weights, reconstructs EfficientNet-B4, exports a self-contained ONNX file, and runs a synthetic-input inference smoke test. The generated file is uploaded as a temporary GitHub Actions artifact for seven days; it is not committed to the app.

A successful smoke test proves only that the exported graph loads and executes. It does not establish recognition accuracy. Real-world validation is still required.

## Candidate B: AutoVision / CarVision

- Model: EfficientNet-V2-S.
- Taxonomy: 896 model-generations across 76 makes, plus a non-car class.
- Mobile formats: TFLite FP16 for Android and Core ML FP16 for iOS.
- Reported clean held-out validation: 93.85% top-1 and 97.88% top-5.

Source:
- https://github.com/bmoldo/carvision

### Decision

Do not ship this model in CAR HUNTER while the app is planned to earn advertising revenue. Its dual license allows free personal/research/noncommercial use, while revenue-generating commercial use requires a paid license.

## Implementation requirements before points

1. Evaluate real street photos, including local-market cars, multiple viewpoints, night/low-light images and partial occlusion.
2. Verify preprocessing, output tensor shape, class mapping and mobile runtime support.
3. Show top candidates and confidence; reject uncertain predictions instead of guessing.
4. Do not award points until the prediction passes validation. Keep evidence pending when offline.
5. Treat make/model/year recognition and identifying one exact physical car as separate problems.
6. Do not use license plates as a mandatory identity key. Prefer privacy-preserving visual fingerprints with server-side duplicate review and conservative thresholds.


## Real-image evaluation tool

A local evaluation runner is available at `tools/evaluate_vehicle_model.py`. It runs the exported ONNX model against a labeled image folder and reports top-1/top-5 accuracy overall and per class.

The test set is intentionally not committed to this repository. Use images you have permission to use, keep a held-out split that was not used for training, and create a CSV with these exact columns:

```csv
filename,label
car_001.jpg,Toyota Camry 2015
car_002.jpg,BMW 3 Series 2012
```

Example command (after downloading and extracting the temporary GitHub Actions artifact and obtaining the source mapping CSV):

```bash
python tools/evaluate_vehicle_model.py \
  --model build/vehicle_classifier_fixed.onnx \
  --mapping build/class_mapping.csv \
  --images-dir test_images \
  --labels-csv test_labels.csv
```

The label text must match the model mapping exactly. The script uses the model card's documented RGB resize and ImageNet normalization. Missing or unreadable images are listed in the JSON report. A tiny or unrepresentative test set is not sufficient evidence for automatic scoring; report the number of examples and results by vehicle class, lighting and viewpoint before making a release decision.
