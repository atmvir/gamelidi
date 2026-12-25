# LIDI — A Psychological Horror Experience

An original, narrative-driven psychological horror game for Android, built with Godot 4.

> Development status: **Prototype foundation — not a finished game.** See [BUILD_STATUS.md](BUILD_STATUS.md) for verified progress and remaining work.

## Current direction

A grounded, atmospheric, 2D exploration horror game focused on environmental storytelling, evidence, dialogue, and consequential choices. The first playable vertical slice is set in an isolated apartment building during a winter blackout.

## Requirements

- Godot 4.4.x (standard build)
- Android export templates matching the installed Godot version
- Android SDK / build tools for Android export

## Run locally

1. Install Godot 4.4.x.
2. Clone this repository.
3. Import the folder containing `project.godot`.
4. Run the main scene.

Keyboard: WASD / arrow keys to move, E / Space to interact.

Android: use the on-screen directional and interaction controls.

## Android build

The repository includes a GitHub Actions workflow at `.github/workflows/android.yml`. It is intended to produce a debug APK and upload it as a workflow artifact. A green workflow is necessary but does not, by itself, prove that the game is complete or bug-free.

1. Open the repository's **Actions** tab.
2. Select **Build Android APK**.
3. Open the latest successful run.
4. Download the `lidi-android-debug` artifact.
5. Extract the ZIP and install the APK on an Android device. You may need to allow installation from that source.

## Project structure

- `scenes/` — game scenes
- `scripts/` — gameplay and UI logic
- `docs/` — design, QA, and asset documentation
- `.github/workflows/` — reproducible CI build

## Quality policy

No claim of release readiness is made until the complete story, progression, save/load, Android controls, device testing, and release build have been implemented and verified. Known issues and exact next steps are tracked in [BUILD_STATUS.md](BUILD_STATUS.md).
