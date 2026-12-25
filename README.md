# Tactical Strike Mobile

Original offline-first 3D FPS prototype for Android, built with Godot 4.

## Android targets
- Hard install and required game-data ceiling: **5 GB combined**.
- Minimum memory target: **4 GB RAM** (requires real-device validation).
- Low preset target: **50–60 FPS where the device can sustain it**.
- Powerful high-refresh devices: **120–144+ FPS target**, only when the phone display and hardware support it.
- Runtime Low/Medium/High presets, Auto/manual FPS caps, adaptive rendering quality, and an Auto fallback down to 50 FPS.
- Full optimization rules and test criteria: [docs/ANDROID_OPTIMIZATION.md](docs/ANDROID_OPTIMIZATION.md).

These FPS values are targets, not guarantees. No APK size or device benchmark is claimed yet.

## Current menu
- Animated title intro
- Play against bots button
- Online button shown grey and disabled until online development begins
- Animated loading screen before entering the prototype arena
- Graphics settings accessible from the main menu

## Current foundation
- Original greybox arena
- Bot navigation foundation
- Local credits and cosmetic inventory data
- Mission progress and reward foundation
- Runtime performance manager with saved settings

## Run
Open the project in Godot 4.3+ and run `scenes/main.tscn`.

Online multiplayer is intentionally unavailable in this build. Counter-Strike assets and map files are not included. Game assets will be original or properly licensed.


## Build APK
A debug ARM64 APK is built automatically by GitHub Actions on pushes to `main`. The build artifact is named `TacticalStrike-Android-debug` and is retained for 14 days. The APK is a development build, not a Play Store release.
