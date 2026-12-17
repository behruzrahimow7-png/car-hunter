# CAR HUNTER

A cross-platform car discovery game built with Flutter.

## Current build

This repository now contains the first Flutter app scaffold with a dark, minimal interface and five main sections:

- **Home** — score overview, scan entry point and how-to-play steps.
- **Scanner** — camera-scan screen layout (live camera and recognition are not connected yet).
- **Garage** — personal collection overview and empty state.
- **Leaderboard** — placeholder for future online rankings.
- **Profile** — guest profile and account/settings entry points.

## Run locally

Install Flutter. Because this repository starts with shared Flutter source, generate the native iOS and Android project folders once, then run:

```bash
flutter pub get
flutter run
```

## Planned development

1. Connect live camera capture (no gallery uploads).
2. Add on-device vehicle recognition for make, model and generation.
3. Save discoveries locally for offline use.
4. Add account sign-in and cloud sync.
5. Verify duplicate discoveries per player on the server.
6. Add rarity and points, then online leaderboards.

## Important

The current build is a UI foundation only. It does not yet access the camera, identify vehicles, award points, persist a garage, or sync accounts. Those features will be implemented in later steps.
