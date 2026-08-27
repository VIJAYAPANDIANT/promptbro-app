# PromptBro 🚀

> **Discover. Copy. Create.**

A Pinterest-style AI prompt discovery app built with Flutter — completely offline.

## ✨ Features

| Feature | Status |
|---------|--------|
| Pinterest-style Masonry Grid | ✅ |
| 100+ AI Prompts Dataset | ✅ |
| Copy Prompt to Clipboard | ✅ |
| Save Prompts (Hive) | ✅ |
| Like Prompts (Hive) | ✅ |
| Collections / Boards (Hive) | ✅ |
| Share Prompts | ✅ |
| Instant Search | ✅ |
| Recent Searches | ✅ |
| Trending Searches | ✅ |
| Browse by Category | ✅ |
| Library (Saved/Liked/Recent) | ✅ |
| Dark Mode (Default) | ✅ |
| Light Mode / System Theme | ✅ |
| Skeleton Loading | ✅ |
| Hero Animations | ✅ |
| Offline First | ✅ |
| No Backend / No Firebase | ✅ |

## 🛠 Tech Stack

- **Flutter** (latest stable) + **Dart**
- **Riverpod** – State management
- **Hive** – Local database
- **SharedPreferences** – Settings persistence
- **go_router** – Navigation
- **Material Design 3** – UI framework
- **google_fonts** (Inter) – Typography
- **flutter_animate** – Animations
- **flutter_staggered_grid_view** – Masonry grid
- **share_plus** – Share feature

## 📁 Project Structure

```
lib/
├── core/
│   ├── constants/     # Colors, app constants, Hive keys
│   ├── theme/         # Material 3 dark theme
│   └── services/      # HiveService, PrefsService
├── data/
│   ├── datasources/   # LocalDataSource (JSON assets)
│   ├── models/        # PromptModel, CategoryModel, CollectionModel
│   └── repositories/  # PromptRepository
├── features/
│   ├── splash/        # Animated splash screen
│   ├── home/          # Masonry grid + pull-to-refresh
│   ├── search/        # Instant search + suggestions
│   ├── categories/    # Category grid + filtered view
│   ├── collections/   # Pinterest boards CRUD
│   ├── library/       # Saved/Liked/Recent tabs
│   ├── prompt_detail/ # Full prompt view + actions
│   └── settings/      # Theme + data management
├── shared/
│   └── widgets/       # PromptCard, SkeletonLoader, MainScaffold
├── app.dart
├── router.dart
└── main.dart

assets/
├── data/
│   ├── prompts.json   # 100+ AI prompts
│   └── categories.json
└── images/
```

## 🚀 Getting Started

### Prerequisites
1. [Flutter SDK](https://flutter.dev/docs/get-started/install) (3.x)
2. Android Studio with Android SDK
3. Android device or emulator (API 21+)

### Setup

```bash
# 1. Navigate to project
cd "C:\Android App"

# 2. Get dependencies
flutter pub get

# 3. Check environment
flutter doctor

# 4. Run on connected device/emulator
flutter run

# 5. Build release APK
flutter build apk --release
```

### APK Location after build
```
build/app/outputs/flutter-apk/app-release.apk
```

## 📱 Emulator Setup

If you don't have an emulator:

```bash
# Using Android CLI
android emulator create --name "Pixel8_API35" --abi "x86_64"
android emulator start Pixel8_API35

# OR via Android Studio:
# Tools → Device Manager → Create Device → Pixel 8 → Android 15 (API 35)
```

## 🎨 Design System

| Token | Value |
|-------|-------|
| Primary | `#6366F1` (Indigo) |
| Background | `#0F172A` (Deep Navy) |
| Surface | `#1E293B` (Slate) |
| Accent | `#22C55E` (Green) |
| Font | Inter (Google Fonts) |

## 📊 Dataset

- **100+ prompts** across 23 categories
- Categories: Cinematic, Portrait, Product Photography, Architecture, Fashion, Luxury Cars, Real Estate, Food, Anime, Ads, Reels, Short Films, Flutter, React, Next.js, Node.js, SaaS, Marketing, Business, Productivity, Resume, Interview

## 🔒 Privacy

- **100% offline** – no data leaves the device
- No analytics, no tracking
- All data stored locally via Hive

---

Made with 💙 using Flutter
