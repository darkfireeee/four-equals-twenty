<div align="center">

<img src="assets/icon_512.png" alt="4=20 app icon" width="112" />

# 4=20

**A calm, minimalist number logic puzzle game for Android — inspired by [4=10](https://play.google.com/store/apps/details?id=app.fourequalsten.fourequalsten_app).**

[![Release](https://img.shields.io/badge/release-v1.2.0-4ADE80?style=flat-square)](https://github.com/darkfireeee/four-equals-twenty/releases/tag/v1.2.0)
[![Platform](https://img.shields.io/badge/platform-Android%206.0%2B-3DDC84?style=flat-square&logo=android&logoColor=white)](https://github.com/darkfireeee/four-equals-twenty/releases/tag/v1.2.0)
[![Built with Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue?style=flat-square)](LICENSE)

*Free, ad-free, offline-first, 8 languages, and all 6 game modes unlocked from day one.*

</div>

---

## Download Android APK (v1.2.0)

Signed release APKs ready to install directly on your Android device (updates cleanly over v1.1.0 without losing progress):

| Build | Target Devices | Size | Download |
| :--- | :--- | :---: | :--- |
| **arm64-v8a** *(Recommended)* | Most modern 64-bit Android smartphones | ~21 MB | [Download `4-equals-20-v1.2.0-arm64-v8a.apk`](https://github.com/darkfireeee/four-equals-twenty/raw/releases/v1.2.0/4-equals-20-v1.2.0-arm64-v8a.apk) |
| **Universal** | Works on all Android architectures | ~52 MB | [Download `4-equals-20-v1.2.0-universal.apk`](https://github.com/darkfireeee/four-equals-twenty/raw/releases/v1.2.0/4-equals-20-v1.2.0-universal.apk) |
| **armeabi-v7a** | Older 32-bit Android devices | ~19 MB | [Download `4-equals-20-v1.2.0-armeabi-v7a.apk`](https://github.com/darkfireeee/four-equals-twenty/raw/releases/v1.2.0/4-equals-20-v1.2.0-armeabi-v7a.apk) |

---

## Screenshots

<div align="center">

| Free Pieces & Desert Dunes | Daily-Limited Help Overlay (1/day) | Solved State & Aurora Forest |
| :---: | :---: | :---: |
| <img src="docs/screenshots/01_game_dunes.png" alt="Gameplay - Desert Dunes" width="240" /> | <img src="docs/screenshots/02_help_overlay.png" alt="Help Overlay with 1/day Solution Limit" width="240" /> | <img src="docs/screenshots/03_game_solved_aurora.png" alt="Victory - Aurora Forest" width="240" /> |

| Moonlit Ocean & Constraints | All 6 Unlocked Modes (`4≠20`) | Encrypted `.420sav` File Backup |
| :---: | :---: | :---: |
| <img src="docs/screenshots/04_game_ocean.png" alt="Gameplay - Moonlit Ocean" width="240" /> | <img src="docs/screenshots/06_modes_screen.png" alt="Game Modes 4≠20" width="240" /> | <img src="docs/screenshots/05_backup_sheet.png" alt="Encrypted File-Only Backup and Transfer" width="240" /> |

</div>

---

## Features

- **Borderless, Free-Floating Draggable Pieces** — No cluttered boxes around digits or symbols. Freely drag and drop numbers to reorder them, drag `+`, `−`, `×`, `÷` between numbers (or drag placed operators off the line to remove them), and position `(` and `)` independently. One-handed tap-to-place and tap-to-swap also work seamlessly.
- **Exact Rational Arithmetic Engine** — Evaluates every expression using exact rational fractions with standard order of operations (PEMDAS/BODMAS), supporting tricky fractional intermediate steps (such as `4 ÷ (1 − 4 ÷ 5) = 20`) with zero floating-point rounding bugs.
- **1,519 Mathematically Verified Levels across 6 Unlocked Modes** — Smooth progressive difficulty curves, including operator-restriction twist levels that disable one or more symbols, plus an **Endless Practice** random generator.
- **Fair 1-Solution-Per-Day Help Overlay (`?`)** — Faithful to the spirit of *4=10*: inspect level numbers and your previous solution, or unlock **at most one solution per calendar day** (with a live countdown until tomorrow once used) so puzzles keep their challenge.
- **Refined Acoustic Tactile Audio & Peaceful Ambient Music** — Low-latency Android `SoundPool` acoustic micro-sounds (delicate glass button micro-tick, velvety felt-wood lift, river-stone ceramic click, muted slide-off brush, hushed wooden double-knock, and stereo celesta/kalimba victory chord) paired with a seamless 48-second calm ambient loop (`MediaPlayer`), toggleable in one tap.
- **5 Varied Minimalist Landscapes** — *Arctic Mountains*, *Twilight Desert Dunes*, *Moonlit Ocean*, *Aurora Pine Forest*, and *Misty Dusk Hills* — cycling automatically as you progress, or selectable in settings alongside Dark (*Night*) and Light (*Paper*) themes.
- **Tamper-Resistant Encrypted `.420sav` File Backup & Transfer** — Move progress across Android phones with zero account required while preventing casual cheating:
  - Strictly **file-only** binary `.420sav` export/import (no readable plain-text, JSON, XML, or copy/paste codes)
  - Encrypted with per-file random salt & nonce (HMAC-SHA256-CTR) and authenticated via Encrypt-then-MAC HMAC-SHA256 — any edited or forged file is rejected immediately
  - Native Android file save (`CREATE_DOCUMENT`), binary file sharing (`FileProvider`), and file picker restore (`OPEN_DOCUMENT`), plus **Android Auto Backup**
- **8 Full Languages with RTL Support** — Automatic system locale detection with instant in-app switching across **English**, **Français**, **Español**, **Deutsch**, **Português**, **Italiano**, **日本語**, and **العربية** (full RTL layout with LTR-locked math expressions).

---

## Game Modes

| Mode | Difficulty | Levels | Description |
| :--- | :---: | ---: | :--- |
| **4=20** *(Main)* | ★★☆☆ | 500 | Progressive main campaign from warmups to expert operator twists |
| **4=24** | ★★☆☆ | 400 | Classic 24-game challenge across 400 curated puzzles |
| **4=12** | ★☆☆☆ | 100 | Relaxed, approachable puzzles |
| **4=100** | ★★★☆ | 75 | High-target brain teasers heavily utilizing parentheses |
| **4=18** | ★★★☆ | 400 | Medium-to-hard progression with symbol constraints |
| **4=4** | ★★★★ | 44 | 44 hand-picked expert challenges |
| **Endless Practice** | ∞ | Unlimited | Randomly generated solvable puzzles for any target |

---

## How to Play

1. Combine the **4 given numbers** using available operators (`+`, `−`, `×`, `÷`) and at most one pair of parentheses `(` `)` so the expression equals the target (`20` in main mode).
2. **Reorder numbers** freely by dragging one onto another, or tapping two numbers to swap.
3. **Place operators** by dragging from the bottom row into any space between digits, or tapping an operator to fill the next slot. Drag a placed operator away (or tap it) to remove it.
4. **Group with parentheses** by dragging `(` before a digit and `)` after a digit (covering 2 or 3 consecutive digits).
5. **Order of operations** applies strictly (`(...)` first, then `×` and `÷`, then `+` and `−`).

---

## Building from Source

### Prerequisites
- Flutter SDK (`>= 3.47` / Dart `>= 3.14`)
- Android SDK (API 36) & JDK 17+

### Commands
```bash
git clone https://github.com/darkfireeee/four-equals-twenty.git
cd four-equals-twenty
flutter pub get
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```

*(Note: For local release signing, create `android/key.properties` pointing to your own `.jks` keystore; you may also pass `--dart-define=VAULT_PEPPER=<your-secret>` to bind `.420sav` backups to your own private build key.)*

---

## Project Structure

```text
lib/
├── main.dart                     # App entrypoint, RTL directionality & theme binding
├── engine/math_engine.dart       # Exact rational evaluator & fast puzzle solver
├── data/levels_data.dart         # 1,519 verified levels across 6 modes
├── state/
│   ├── game_controller.dart      # Board state, persistence, audio & 1/day solution quota
│   └── backup_codec.dart         # Encrypted & HMAC-authenticated binary .420sav vault
├── audio/
│   ├── sound_service.dart        # MethodChannel bridge to Android SoundPool/MediaPlayer
│   └── backup_channel.dart       # MethodChannel bridge to Android SAF & FileProvider
├── theme/app_theme.dart          # Minimalist Dark (Night) & Light (Paper) palettes
├── l10n/strings.dart             # 8-language localization (EN, FR, ES, DE, PT, IT, JA, AR)
└── ui/
    ├── game_screen.dart          # 5 landscape horizons, free pieces & daily-limited help overlay
    ├── modes_screen.dart         # 4≠20 mode selector
    ├── level_selector_screen.dart# Level grid
    └── settings_sheet.dart       # Settings, 8-language picker, rules & .420sav backup sheet
```

---

## License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.
