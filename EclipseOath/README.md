# Eclipse Oath — Android Action RPG

A compact, original, offline 2D top-down fantasy action RPG built with Godot 4.3.

## Current playable prototype

- Landscape Android controls: virtual movement pad, Attack, Skill, Dodge, Talk, Potion.
- Three selectable classes: Vanguard, Ranger and Arcanist.
- Three connected regions: Lanternfall, the Shardwood and the Eclipse Shrine.
- Main quest: help Elder Rowan, defeat Gloom Wolves, collect Dusk Shards and defeat the Eclipse Guardian.
- Optional bandit quest from Scout Elio.
- NPC merchant and smith, gold, potions, weapon and armor upgrades.
- XP, levels, class skills and local save/load.

## Build APK with GitHub Actions

The workflow is `.github/workflows/eclipse-oath-android.yml`. It installs Godot 4.3, Android SDK packages and export templates, validates the project, then exports a debug APK for arm64-v8a.

1. Open the repository's **Actions** tab.
2. Select **Eclipse Oath Android APK**.
3. Choose **Run workflow** on branch `eclipse-oath-android` (or wait for a push build).
4. Open the completed run and download the `Eclipse-Oath-Android-APK` artifact.
5. Extract the ZIP and install `EclipseOath-debug.apk` on an Android device.

The APK is a debug build for testing, not a Play Store release. The 30 MB target is not guaranteed until the first successful export; the workflow reports the actual file size.

## Controls

- Move: on-screen pad at lower-left.
- Attack / Skill / Dodge: buttons on lower-right.
- Talk: approach an NPC and tap TALK.
- Potion: restores HP and MP.
- SAVE: saves progress on the device.
- CLASS: cycles Vanguard, Ranger and Arcanist.
- Keyboard testing: arrow keys, Space/J, E/K, Q/L, F/Enter, R/H.

## Project structure

- `project.godot`: Godot project settings.
- `scenes/main.tscn`: main scene.
- `scripts/main.gd`: world, combat, quests, UI, touch input and save system.
- `export_presets.cfg`: Android export configuration.
