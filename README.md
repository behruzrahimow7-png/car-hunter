# CAR HUNTER

A cross-platform car discovery game built with Flutter.

## Current build

This repository now contains the first Flutter app scaffold with a dark, minimal interface and five main sections:

- **Home** — score overview, scan entry point and how-to-play steps.
- **Scanner** — live camera capture with a guided three-frame evidence flow. Gallery uploads are not offered.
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

1. Add on-device vehicle recognition for make, model and generation using a commercially permitted model.
2. Add frame-quality and screen-recapture analysis; multi-angle capture alone is not proof that a scene is real.
3. Save scan evidence and pending discoveries locally for offline use.
4. Add account sign-in and secure cloud sync.
5. Verify duplicate discoveries per player on the server.
6. Add rarity and points only after recognition and anti-cheat checks are validated.

## Important

The scanner currently captures three frames from the in-app camera and labels the result as pending evidence. This is not a completed anti-cheat system: display-recapture detection, vehicle recognition, account-backed duplicate checks, server verification, persistent garage storage and points are not implemented. No points are awarded by the current build. A camera-only capture flow reduces casual gallery misuse but cannot prove that a photographed scene is genuine.
