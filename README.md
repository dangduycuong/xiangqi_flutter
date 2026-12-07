# Xiangqi Master (Cờ Tướng) ♟️

A traditional Chinese Chess (Xiangqi) mobile game built with **Flutter**, featuring a clean wooden aesthetic, multi-language support, classic endgame puzzles, and an ultra-strong AI powered by **Pikafish** via Dart FFI.

## ✨ Key Features

- **Multi-Level AI Engine:** 5 adjustable difficulty levels powered by the native C++ Pikafish engine (from Novice to Xiangqi King).
- **2-Player Pass & Play:** Play face-to-face on the same device with optional board flipping and move timers.
- **Classic Endgame Puzzles (Cờ Thế):** Curated tactical puzzles across 3 difficulty tiers (Basic, Intermediate, Master) with real-time AI hints.
- **Custom Board Editor:** Set up custom board positions, validate rules, and save your own puzzles locally.
- **6 Languages Supported:** English, Tiếng Việt, 简体中文 (Simplified Chinese), 繁體中文 (Traditional Chinese), 日本語 (Japanese), and 한국어 (Korean).

## 🛠 Tech Stack

- **Framework:** Flutter & Dart
- **State Management:** `flutter_bloc`
- **AI Engine:** [Pikafish](https://github.com) (C++ compiled natively for iOS & Android via `dart:ffi`)
- **Local Storage:** `shared_preferences`

## 🚀 Getting Started

1. Clone the repository:
   ```bash
   git clone https://github.com/dangduycuong/xiangqi_flutter.git
   cd xiangqi_flutter
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run --release
   ```

## 📄 Open Source License & Attribution

This project integrates the **Pikafish** chess engine (derived from Stockfish). In compliance with its licensing terms, this repository is licensed under the **GNU General Public License v3.0 (GPL-3.0)** — see the [LICENSE](LICENSE) file for details.

- **Pikafish Engine:** Copyright © Stockfish & Pikafish developers.
