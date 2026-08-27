<div align="center">

# ⚡ PromptBro

### *Discover. Copy. Create.*

[![Flutter](https://img.shields.io/badge/Flutter-3.47.1-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.13.1-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Android](https://img.shields.io/badge/Android-API%2021+-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://developer.android.com)
[![Offline First](https://img.shields.io/badge/Offline-100%25%20Local-22C55E?style=for-the-badge)](https://github.com/VIJAYAPANDIANT/2)
[![License](https://img.shields.io/badge/License-MIT-blue?style=for-the-badge)](LICENSE)

**PromptBro** is a Pinterest-style mobile platform designed for AI creators, developers, designers, and marketers to discover, browse, organize, copy, and manage high-quality AI prompts. 

This MVP is built **100% offline first** with **no backend, no Firebase, and no authentication required**. All prompt collections, category datasets, and persistence mechanisms run directly on-device.

---

</div>

## 📑 Table of Contents

- [✨ Key Features](#-key-features)
- [📱 Screenshots & UI Highlights](#-screenshots--ui-highlights)
- [🏛️ Architecture & Tech Stack](#️-architecture--tech-stack)
- [📂 Project Structure](#-project-structure)
- [📊 Dataset Overview](#-dataset-overview)
- [💾 Local Data & Persistence Architecture](#-local-data--persistence-architecture)
- [🚀 Quick Start & Installation](#-quick-start--installation)
- [🤖 Android Emulator Setup](#-android-emulator-setup)
- [🏗️ Building Release APK](#️-building-release-apk)
- [🧪 Running Automated Tests](#-running-automated-tests)
- [🎨 Design Tokens & UI Specs](#-design-tokens--ui-specs)
- [🤝 Contributing & License](#-contributing--license)

---

## ✨ Key Features

### 🌟 1. Discovery & Home Screen
- **Pinterest-Style Masonry Grid**: Powered by `flutter_staggered_grid_view` with varying aspect ratios for visual immersion.
- **Hero Image Transitions**: Seamless image expand and contract transitions.
- **Pull-To-Refresh & Infinite Feel**: Fast local asset pagination and refresh animations.
- **Skeleton Shimmer Loaders**: Shimmer loaders for loading states.

### 🔍 2. Instant Local Search Engine
- **Full-Text Multi-Field Search**: Real-time matching across prompt titles, categories, descriptions, and hashtags.
- **Recent Searches**: Search query history with individual deletion and "Clear All".
- **Trending Searches**: Curated trending prompts for quick discovery.

### 🗂️ 3. 23 Categorized Channels
- Browse prompts across 4 main domains:
  - 🎨 **Image Prompts**: Cinematic, Portrait, Product Photography, Architecture, Fashion, Luxury Cars, Real Estate, Food, Anime
  - 🎬 **Video Prompts**: Ads, Reels, Short Films, Cinematic Videos
  - 💻 **Coding Prompts**: Flutter, React, Next.js, Node.js, SaaS
  - 🤖 **ChatGPT & AI Prompts**: Marketing, Business, Productivity, Resume, Interview

### 📌 4. Pinterest-Style Collections (Boards)
- **Custom Boards**: Create custom collections (e.g., *Favorite Prompts*, *Flutter Templates*, *Midjourney Styles*).
- **CRUD Operations**: Create, rename, delete collections, and add/remove prompts via bottom sheet.
- **Hive Database Integration**: Persistent storage across restarts.

### 📋 5. Prompt Detail & Interactive Actions
- **Code-Style Container**: Monospace prompt display with macOS-style traffic light header.
- **One-Tap Copy**: Instant clipboard copy with animated SnackBar confirmation.
- **Like & Save Toggles**: Real-time state updates with reactive Riverpod notifiers.
- **Native Share**: Share prompt text to any messaging or social app via `share_plus`.

### 📚 6. Personal Library & Settings
- **3-Tab Library**: View **Saved**, **Liked**, and **Recently Viewed** prompts.
- **Appearance Control**: Switch between **Dark Mode (Default)**, **Light Mode**, or **System Theme**.
- **Data Management**: Clear search history or reset app data with a single tap.

---

## 🏛️ Architecture & Tech Stack

PromptBro follows **Clean Architecture** principles combined with **MVVM** and **Riverpod** for reactive state management.

```
┌──────────────────────────────────────────────────────────┐
│                   PRESENTATION LAYER                     │
│   Widgets, Screens, GoRouter, Riverpod Notifiers, UI     │
└────────────────────────────┬─────────────────────────────┘
                             │
┌────────────────────────────▼─────────────────────────────┐
│                      DOMAIN LAYER                        │
│             Entities, Repositories (Contracts)           │
└────────────────────────────┬─────────────────────────────┘
                             │
┌────────────────────────────▼─────────────────────────────┐
│                      DATA LAYER                          │
│   LocalDataSource (JSON Assets), HiveService, Models     │
└──────────────────────────────────────────────────────────┘
```

### Core Libraries

| Package | Version | Purpose |
|---|---|---|
| [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod) | `^2.5.1` | Reactive state management |
| [`go_router`](https://pub.dev/packages/go_router) | `^14.2.0` | Declarative routing & ShellRoute navigation |
| [`hive_flutter`](https://pub.dev/packages/hive_flutter) | `^1.1.0` | Fast key-value local NoSQL database |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | `^2.3.2` | Persistent settings & theme storage |
| [`flutter_staggered_grid_view`](https://pub.dev/packages/flutter_staggered_grid_view) | `^0.7.0` | Staggered Pinterest masonry grid |
| [`flutter_animate`](https://pub.dev/packages/flutter_animate) | `^4.5.0` | Fluid animations & micro-interactions |
| [`google_fonts`](https://pub.dev/packages/google_fonts) | `^6.2.1` | Inter typography font family |
| [`share_plus`](https://pub.dev/packages/share_plus) | `^10.0.0` | Cross-platform native share dialog |

---

## 📂 Project Structure

```
lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart         # Hex design tokens & category palettes
│   │   ├── app_constants.dart      # Application limits, keys, and paths
│   │   └── hive_constants.dart     # Hive box identifiers
│   ├── services/
│   │   ├── hive_service.dart       # Hive CRUD & local database operations
│   │   └── prefs_service.dart      # SharedPreferences theme & settings
│   ├── theme/
│   │   └── app_theme.dart          # Material 3 Dark & Light ThemeData (Inter font)
│   └── utils/
│       └── extensions.dart         # String, Int, DateTime, BuildContext helpers
├── data/
│   ├── datasources/
│   │   └── local_data_source.dart  # JSON asset loader & memory cache
│   ├── models/
│   │   ├── category_model.dart     # Category data entity
│   │   ├── collection_model.dart   # Hive board model & TypeAdapter
│   │   ├── collection_model.g.dart # Generated Hive adapter
│   │   └── prompt_model.dart       # Prompt JSON serializable model
│   └── repositories/
│       └── prompt_repository.dart  # Single source of truth repository
├── features/
│   ├── splash/
│   │   └── splash_screen.dart      # Animated startup screen
│   ├── home/
│   │   └── home_screen.dart        # Masonry grid & pull-to-refresh
│   ├── search/
│   │   └── search_screen.dart      # Instant search & history
│   ├── categories/
│   │   ├── categories_screen.dart  # Category channels grid
│   │   └── category_prompts_screen.dart # Filtered category view
│   ├── collections/
│   │   └── collections_screen.dart # Boards CRUD interface
│   ├── library/
│   │   └── library_screen.dart     # Saved, Liked, and Recent tabs
│   ├── prompt_detail/
│   │   └── prompt_detail_screen.dart # Detail view, copy & share actions
│   └── settings/
│       └── settings_screen.dart    # Theme selector & data reset
├── shared/
│   └── widgets/
│       ├── main_scaffold.dart      # Bottom navigation shell
│       ├── prompt_card.dart        # Masonry prompt card widget
│       └── skeleton_loader.dart    # Shimmer loading placeholders
├── app.dart                        # MaterialApp root with theme & router
├── main.dart                       # App initialization entry point
└── router.dart                     # GoRouter route hierarchy
```

---

## 📊 Dataset Overview

PromptBro bundles **100+ prompt templates** across **23 categories** stored in `assets/data/prompts.json`:

```json
{
  "id": "img_001",
  "title": "Cinematic Golden Hour Portrait",
  "description": "A breathtaking cinematic portrait shot during golden hour with warm, dramatic lighting.",
  "category": "Cinematic",
  "tags": ["portrait", "cinematic", "golden hour", "dramatic", "photography"],
  "image": "https://picsum.photos/seed/img001/400/600",
  "likes": 2847,
  "copies": 1203,
  "prompt": "Cinematic portrait photography, golden hour lighting, 35mm film look, dramatic warm tones, subject gazing into distance, shallow depth of field, bokeh background, film grain texture, professional color grade, anamorphic lens flare, high contrast shadows, editorial magazine style --ar 2:3 --style raw --v 6"
}
```

---

## 💾 Local Data & Persistence Architecture

PromptBro requires zero network connection for all core functionality:

1. **Hive Boxes**:
   - `saved_prompts`: Stored IDs of bookmarked prompts.
   - `liked_prompts`: Stored IDs of liked prompts.
   - `collections`: User-created board objects (`CollectionModel`).
   - `recent_searches`: Search query strings (capped at 10 items).
   - `recently_viewed`: Prompt access history (capped at 20 items).
2. **SharedPreferences**:
   - `theme_mode`: Current theme selection (`dark`, `light`, `system`).
   - `onboarding_done`: First-run initialization state.

---

## 🚀 Quick Start & Installation

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (3.22+ or 3.47+ recommended)
- [Dart SDK](https://dart.dev) (3.0+)
- Android Studio with Android SDK (API Level 21 to 35)

### Installation Steps

```powershell
# 1. Clone the repository
git clone https://github.com/VIJAYAPANDIANT/2.git
cd 2

# 2. Get Flutter dependencies
flutter pub get

# 3. Verify environment
flutter doctor

# 4. Launch on connected device or emulator
flutter run
```

---

## 🤖 Android Emulator Setup

If you need to set up a virtual device:

1. Open **Android Studio** → **Virtual Device Manager**.
2. Click **Create Device** → Select **Pixel 8**.
3. Choose **Android 15 (VanillaIceCream - API 35)** or **Android 14 (API 34)**.
4. Launch emulator from CLI:
   ```powershell
   flutter emulators
   flutter emulators --launch <emulator_id>
   flutter run
   ```

---

## 🏗️ Building Release APK

To create an optimized, release-ready Android APK:

```powershell
flutter build apk --release
```

The compiled APK will be output to:
```
build/app/outputs/flutter-apk/app-release.apk
```

---

## 🧪 Running Automated Tests

PromptBro includes unit tests covering model serialization, deserialization, and collections manipulation:

```powershell
flutter test
```

Expected output:
```
00:00 +0: Data Models Unit Tests PromptModel serialization & deserialization
00:00 +1: Data Models Unit Tests CategoryModel deserialization
00:00 +2: Data Models Unit Tests CollectionModel copyWith and manipulations
00:00 +3: All tests passed!
```

---

## 🎨 Design Tokens & UI Specs

| Token | Hex Value | Preview | Role |
|---|---|:---:|---|
| **Primary** | `#6366F1` | 🟪 | Action buttons, active navigation indicators, brand accents |
| **Background** | `#0F172A` | ⬛ | Dark mode background |
| **Surface** | `#1E293B` | ◼️ | Card surfaces, bottom sheets, navigation bar |
| **Accent** | `#22C55E` | 🟩 | Success notifications, copy confirmation badges |
| **Divider** | `#334155` | ◽ | Card borders, dividers, subtle separators |
| **Text Primary** | `#FFFFFF` | ⬜ | Main headers, titles, high-contrast labels |
| **Text Secondary** | `#94A3B8` | 🔘 | Descriptions, timestamps, secondary captions |

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

<div align="center">

Made with 💙 by **Vijaya Pandian**

</div>
