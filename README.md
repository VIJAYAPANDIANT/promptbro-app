<div align="center">

# ⚡ PromptBro

### *Discover. Copy. Create.*

[![Flutter](https://img.shields.io/badge/Flutter-3.47.1-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.13.1-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20Web-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://promptbro-app.vercel.app)
[![Offline First](https://img.shields.io/badge/Storage-100%25%20Local-22C55E?style=for-the-badge)](https://github.com/VIJAYAPANDIANT/promptbro-app)
[![Live Demo](https://img.shields.io/badge/Vercel-Live%20Web%20App-000000?style=for-the-badge&logo=vercel&logoColor=white)](https://promptbro-app.vercel.app)

**PromptBro** is a Pinterest-style cross-platform (Android & Web) application for AI creators, developers, designers, and marketers to discover, organize, copy, and manage high-quality AI prompts.

Built **100% local-first** with **no backend, no Firebase, and no authentication required** — all prompt datasets, collections, and user preferences persist directly on-device (Hive files on Android, IndexedDB/localStorage on Web).

**[🚀 Live Web App](https://promptbro-app.vercel.app)**

</div>

---

## 📑 Table of Contents

- [✨ Key Features](#-key-features)
- [🏛️ Architecture & Tech Stack](#️-architecture--tech-stack)
- [📂 Project Structure](#-project-structure)
- [📊 Dataset Overview](#-dataset-overview)
- [💾 Local Data & Persistence](#-local-data--persistence)
- [🚀 Quick Start](#-quick-start)
- [🌐 Web Deployment (Vercel)](#-web-deployment-vercel)
- [🤖 Android Setup & Release APK](#-android-setup--release-apk)
- [🧪 Automated Tests](#-automated-tests)
- [🎨 Design Tokens](#-design-tokens)

---

## ✨ Key Features

### 🌟 1. Discovery & Home Feed
- **Pinterest-Style Masonry Grid**: Staggered multi-aspect-ratio cards powered by `flutter_staggered_grid_view`.
- **Hero Image Transitions**: Smooth image transitions into prompt details.
- **Skeleton Loaders & Pull-to-Refresh**: Shimmer placeholders during loading and quick scroll-to-top FAB.

### 🔍 2. Instant Local Search
- **Multi-Field Filtering**: Real-time search across prompt titles, categories, descriptions, and tags.
- **Search History & Trending**: Persistent recent searches (individually removable or clearable) alongside curated trending queries.

### 🗂️ 3. 23 Categorized Channels
Browse **93 curated prompts** across 4 domains:
- 🎨 **Image Prompts**: Cinematic, Portrait, Product Photography, Architecture, Fashion, Luxury Cars, Real Estate, Food, Anime
- 🎬 **Video Prompts**: Ads, Reels, Short Films, Cinematic Videos
- 💻 **Coding Prompts**: Flutter, React, Next.js, Node.js, SaaS
- 🤖 **ChatGPT & AI Prompts**: Marketing, Business, Productivity, Resume, Interview

### 📌 4. Pinterest-Style Collections (Boards) with Cover Images
- **Custom Cover Images**: Set a cover image when creating or editing a collection by **uploading from your device** (`image_picker`), **pasting an image URL**, or picking from **curated cover presets**.
- **Full Board Management**: Create, rename, change cover images, delete collections, and add prompts directly from the prompt detail sheet.
- **Cross-Platform Cover Rendering**: `CollectionCoverImage` renders both `data:image/*` base64 data URIs and remote `http(s)` URLs with automatic gradient fallback.

### 📋 5. Prompt Detail & Actions
- **Code-Style Prompt Container**: Monospace `prompt.txt` card with macOS-inspired header bar and selectable text.
- **One-Tap Copy & Share**: Instant clipboard copy with confirmation SnackBar and native sharing via `share_plus`.
- **Synced Save & Like Toggles**: Reactive Riverpod state stays synchronized across Home, Search, Categories, Detail, and Library.

### 📚 6. Reactive Library & Theme Support
- **3-Tab Personal Library**: Real-time **Saved**, **Liked**, and **Recent** tabs synced via reactive `StateNotifier`s.
- **Full Dark & Light Modes**: Switch seamlessly between **Dark Mode**, **Light Mode**, and **System Default** across every screen and component.
- **Data Controls**: Clear search history or reset all saved/liked/collection data from Settings.

---

## 🏛️ Architecture & Tech Stack

PromptBro follows a **feature-first layered architecture** with **Riverpod** reactive state management, **GoRouter** navigation, and **Hive** local persistence.

```
┌──────────────────────────────────────────────────────────┐
│                   PRESENTATION LAYER                     │
│   Screens, Shared Widgets, GoRouter, AppTheme (M3)       │
└────────────────────────────┬─────────────────────────────┘
                             │
┌────────────────────────────▼─────────────────────────────┐
│                    STATE & REPOSITORY                    │
│   Riverpod Notifiers (Saved/Liked/Recent/Collections)    │
│   PromptRepository                                       │
└────────────────────────────┬─────────────────────────────┘
                             │
┌────────────────────────────▼─────────────────────────────┐
│                      DATA LAYER                          │
│   LocalDataSource (JSON Assets), HiveService, Prefs      │
└──────────────────────────────────────────────────────────┘
```

### Core Packages

| Package | Version | Purpose |
|---|---|---|
| [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod) | `^2.5.1` | Reactive state management & providers |
| [`go_router`](https://pub.dev/packages/go_router) | `^14.2.0` | Declarative routing & `ShellRoute` navigation |
| [`hive`](https://pub.dev/packages/hive) / [`hive_flutter`](https://pub.dev/packages/hive_flutter) | `^2.2.3` / `^1.1.0` | Local NoSQL storage (files on mobile, IndexedDB on web) |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | `^2.3.2` | Persistent theme & settings storage |
| [`image_picker`](https://pub.dev/packages/image_picker) | `^1.2.4` | Cross-platform device image selection for collection covers |
| [`flutter_staggered_grid_view`](https://pub.dev/packages/flutter_staggered_grid_view) | `^0.7.0` | Masonry grid layout |
| [`flutter_animate`](https://pub.dev/packages/flutter_animate) | `^4.5.0` | Micro-interactions & shimmer loaders |
| [`google_fonts`](https://pub.dev/packages/google_fonts) | `^6.2.1` | `Inter` typography across light and dark themes |
| [`share_plus`](https://pub.dev/packages/share_plus) | `^10.0.0` | Cross-platform prompt sharing |

---

## 📂 Project Structure

```
promptbro-app/
├── android/                        # Android Gradle & native config (API 21+)
├── web/                            # Flutter Web entrypoint, manifest, and icons
├── assets/
│   └── data/
│       ├── categories.json         # 23 category definitions
│       └── prompts.json            # 93 curated prompt templates
├── lib/
│   ├── core/
│   │   ├── constants/              # AppColors (dark + light), AppConstants, HiveConstants
│   │   ├── services/               # HiveService, PrefsService (ThemeModeNotifier)
│   │   ├── theme/                  # Material 3 Dark & Light ThemeData
│   │   └── utils/                  # Context theme helpers & formatting extensions
│   ├── data/
│   │   ├── datasources/            # LocalDataSource (JSON loader & ordered lookups)
│   │   ├── models/                 # PromptModel, CategoryModel, CollectionModel (+ Hive adapter)
│   │   └── repositories/           # PromptRepository & reactive ID notifiers
│   ├── features/
│   │   ├── splash/                 # Animated startup screen
│   │   ├── home/                   # Masonry prompt discovery feed
│   │   ├── search/                 # Instant search, recent queries & trending tags
│   │   ├── categories/             # 23 category channels & filtered views
│   │   ├── collections/            # Custom boards CRUD & cover image picker
│   │   ├── library/                # Reactive Saved, Liked & Recent tabs
│   │   ├── prompt_detail/          # Prompt viewer, copy, share & board assignment
│   │   └── settings/               # Theme mode switcher & data management
│   ├── shared/
│   │   └── widgets/                # MainScaffold, PromptCard, CollectionCoverImage, SkeletonLoader
│   ├── app.dart                    # Root MaterialApp.router
│   ├── main.dart                   # Hive & SharedPreferences initialization
│   └── router.dart                 # GoRouter configuration
├── test/
│   ├── models_test.dart            # Model serialization & copyWith unit tests
│   └── app_fixes_test.dart         # Hive persistence, Library sync, Light Mode & Collection cover tests
├── vercel.json                     # Vercel Flutter 3.47.1 build & SPA rewrite config
└── pubspec.yaml
```

---

## 📊 Dataset Overview

PromptBro bundles **93 prompt templates** across **23 categories** in `assets/data/prompts.json`:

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
  "prompt": "Cinematic portrait photography, golden hour lighting..."
}
```

---

## 💾 Local Data & Persistence

1. **Hive Boxes** (`Hive.initFlutter()`):
   - `saved_prompts`: Saved prompt IDs
   - `liked_prompts`: Liked prompt IDs
   - `collections`: `CollectionModel` boards (including `coverImage` data URIs/URLs)
   - `recent_searches`: Search query history (up to 10 items)
   - `recently_viewed`: Viewed prompt history (up to 20 items)
2. **SharedPreferences**:
   - `theme_mode`: Selected appearance (`dark`, `light`, or `system`)

---

## 🚀 Quick Start

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (`3.47.1` / Dart `3.13.1` or compatible `>=3.0.0 <4.0.0`)
- Chrome (for Web) or Android Studio / Android SDK (for Android)

### Run Locally

```powershell
# 1. Clone the repository
git clone https://github.com/VIJAYAPANDIANT/promptbro-app.git
cd promptbro-app

# 2. Install dependencies
flutter pub get

# 3. Verify environment
flutter doctor

# 4. Run on Web (Chrome) or connected Android device/emulator
flutter run -d chrome
# or
flutter run
```

---

## 🌐 Web Deployment (Vercel)

This repository includes [vercel.json](vercel.json) and `.vercelignore` configured to build Flutter `3.47.1` for Web (`outputDirectory: "build/web"`) with SPA route rewrites to `/index.html`.

- **GitHub Integration**: Connect `VIJAYAPANDIANT/promptbro-app` in Vercel with the repository root (`.`) as Root Directory — every push to `main` builds and deploys automatically.
- **CLI Deploy**:
  ```powershell
  flutter build web --release
  vercel deploy --prod
  ```
- **Live URL**: [https://promptbro-app.vercel.app](https://promptbro-app.vercel.app)

---

## 🤖 Android Setup & Release APK

```powershell
# List or launch an Android emulator
flutter emulators
flutter emulators --launch <emulator_id>
flutter run

# Build optimized release APK
flutter build apk --release
```

Output path: `build/app/outputs/flutter-apk/app-release.apk`

---

## 🧪 Automated Tests

Run static analysis and the full unit/widget test suite:

```powershell
flutter analyze
flutter test
```

Test coverage across `test/models_test.dart` and `test/app_fixes_test.dart` (7 tests):
- `PromptModel`, `CategoryModel`, and `CollectionModel` serialization & `copyWith`
- `SavedPromptIdsNotifier` Hive persistence
- `LibraryScreen` immediate reactive updates on save/unsave
- `SettingsScreen` Light Mode theme and scaffold switching
- `CollectionsScreen` cover image picker dialog & cover rendering

---

## 🎨 Design Tokens

| Token | Dark Mode | Light Mode | Role |
|---|:---:|:---:|---|
| **Primary** | `#6366F1` | `#6366F1` | Actions, active indicators, brand accents |
| **Background** | `#0F172A` | `#F8FAFC` | Screen backgrounds |
| **Surface** | `#1E293B` | `#FFFFFF` | Cards, dialogs, sheets, navigation bar |
| **Accent** | `#22C55E` | `#22C55E` | Confirmation badges & status |
| **Divider** | `#334155` | `#E2E8F0` | Borders and subtle separators |
| **Text Primary** | `#FFFFFF` | `#0F172A` | Headers and primary labels |
| **Text Secondary** | `#94A3B8` | `#475569` | Descriptions and secondary metadata |

---

<div align="center">

Built with Flutter & Dart by **Vijayapandian T**

</div>
