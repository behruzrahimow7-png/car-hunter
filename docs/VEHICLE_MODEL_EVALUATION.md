# Vehicle Recognition Model Evaluation

Updated: 2026-12-17

## Decision

Do not integrate a vehicle classifier into the scoring path yet. The available candidate with a permissive commercial license has insufficient documented accuracy for automatic points, and its mobile export needs technical verification.

## Candidate A: Jordo23/vehicle-classifier

- Model: EfficientNet-B4.
- Task: make, model and year classification.
- Taxonomy: 8,949 make/model/year classes.
- Input: 380 × 380 RGB.
- License: MIT; the model card explicitly permits personal and commercial use.
- Reported performance: approximately 50% top-1 and 75–80% top-5.
- Published files: 130 MB PyTorch checkpoint, approximately 1 MB ONNX export, and 346 KB class mapping.

Sources:
- https://huggingface.co/Jordo23/vehicle-classifier

### Risks

1. A 50% top-1 result is not reliable enough to award rarity-based points automatically.
2. The model card says performance is best on clear, well-lit images and may degrade for unusual angles, occlusion, rare/old vehicles and modified cars.
3. The unusually small ONNX export (about 1 MB versus a 130 MB checkpoint) must be inspected for graph contents, external weights, quantization and output compatibility before mobile integration.
4. The training dataset VMMRdb covers vehicles from 1950–2016 and was collected across US metro areas. Coverage of newer models and regional vehicle variants may be weak.

## Candidate B: AutoVision / CarVision

- Model: EfficientNet-V2-S.
- Taxonomy: 896 model-generations across 76 makes, plus a non-car class.
- Mobile formats: 44 MB TFLite FP16 for Android and Core ML FP16 for iOS.
- Reported clean held-out validation: 93.85% top-1 and 97.88% top-5.
- Has confidence-based rejection for non-car, low-confidence and ambiguous images.

Source:
- https://github.com/bmoldo/carvision

### Decision

Do not ship this model in CAR HUNTER while the app is planned to earn advertising revenue. The repository and weights are dual-licensed: free for personal/research/noncommercial use, while revenue-generating commercial use requires a paid license. Its published on-device Indie tier is $1,990/year. A free evaluation is not a production license.

## Implementation requirements before points

1. Run a reproducible evaluation set of real street photos, including local-market cars, multiple viewpoints, night/low-light images and partial occlusion.
2. Verify model artifact integrity, preprocessing, output tensor shape, class mapping and mobile runtime support.
3. Show top candidates and confidence; reject uncertain predictions instead of guessing.
4. Do not award points until the prediction passes validation. Keep the user's captured evidence pending when offline.
5. Treat make/model/year recognition and identifying one exact physical car as separate problems. A classifier that predicts a model year does not identify a unique vehicle instance.
6. Do not use license plates as a mandatory identity key. Prefer privacy-preserving visual fingerprints with server-side duplicate review and conservative thresholds.

## Next technical step

Build a model-evaluation harness for Jordo23's ONNX artifact and verify the exported graph and class mapping. If the ONNX export is incomplete or incompatible, evaluate conversion from the 130 MB checkpoint to a mobile format. Do not add the model to the production scanner until it passes this gate.
