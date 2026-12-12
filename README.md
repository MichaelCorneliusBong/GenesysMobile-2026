<div align="center">

# 📱 Genesys Meta Mobile

### The mobile companion app for the **Yu-Gi-Oh! Genesys** format

Decks · Tier lists · Card search · Guides · Articles

<br>

[Features](#-features) · [Tech Stack](#-tech-stack) · [Backend API](#-backend-api) · [Getting Started](#-getting-started)

</div>

---

## 📖 About

**Genesys Meta Mobile** is a Flutter app that brings the [Genesys Meta](https://genesys.genesysmeta.web.id) website to your phone. It reads data from the Genesys Meta backend over **GraphQL** and lets players browse tournament decks, check card Genesys point values, follow tier lists, and read strategy guides and news, all in a dark, card-game-inspired interface.

> 🎓 Built as a capstone project at **Universitas Esa Unggul**. Planning documents (PRD, BRD and Figma design notes) are in [`docs/`](docs/).

---

## ✨ Features

### 📚 Content (live data from the API)

| | Feature | What it shows |
|:-:|---|---|
| 🏠 | **Home** | Hero banner, platform highlights and a feed of recent content |
| 🗂️ | **Archetypes** | Archetype list with thumbnails, descriptions and deck counts, plus a detail page per archetype |
| 🃏 | **Decks** | Tournament decks with total Genesys points, difficulty, placement, tournament name, author, source and event date |
| 🔎 | **Deck detail** | Full card list for a deck, grouped by role |
| 🏆 | **Tier lists** | Tier lists with archetypes ranked by tier and a featured card for each |
| 🎴 | **Cards** | Searchable card database with filters for type, attribute and level |
| 🧩 | **Card detail** | Art, stats (ATK, DEF, level, race, attribute), Genesys points, description and **card synergy** suggestions |
| 📘 | **Guides** | Strategy guides linked to archetypes, with rich-text rendering |
| 📰 | **Articles** | News and article pages with rich-text rendering |

### 👤 Member area

| | Feature | What it does |
|:-:|---|---|
| 🔐 | **Login and Register** | Create an account and sign in, with a "remember me" option (`/login` · `/register`) |
| 🔖 | **Bookmarks** | Save your favorite decks and find them again in one place (`/bookmarks`) |
| 🧠 | **Genesys Point Quiz** | Guess the Genesys point value of cards and test how well you know the format (`/quiz`) |
| ⚙️ | **Profile** | Your stats (bookmarks, quizzes played, highest score, last quiz result) and account settings: name, email and password (`/profile`) |

### 🧭 Navigation

A bottom navigation bar with **Home · Decks · Tier List · Cards · Guides**, plus loading, empty and error-with-retry states for every API-backed screen.

---

## 🧰 Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | Flutter (Dart, Material 3, dark theme) |
| **State management** | Riverpod (`flutter_riverpod` 2.6) with `FutureProvider.autoDispose` |
| **Networking** | `http` with a minimal custom GraphQL client (POST JSON, 25 s timeout) |
| **Images** | `cached_network_image` |
| **Linting** | `flutter_lints` |
| **Platforms** | Android, iOS, Web, Windows, macOS, Linux (Flutter scaffolding included) |

App ID: `esaunggul.ac.id.genesysmobile_2026`

---

## 🔌 Backend API

The app talks to the Genesys Meta backend through a GraphQL endpoint (Strawberry on FastAPI). The catalog queries are defined in [`lib/api/queries.dart`](lib/api/queries.dart):

`Cards` · `Card` · `CardSynergy` · `Archetypes` · `Decks` · `Deck` · `Guides` · `Guide` · `Articles` · `Article` · `TierLists` · `TierList`

The endpoint is configured in [`lib/config/api_config.dart`](lib/config/api_config.dart) and can be overridden at build time:

| Setting | Default | Purpose |
|---|---|---|
| `GRAPHQL_URL` | `https://genesys.genesysmeta.web.id/graphql` | GraphQL endpoint |
| `STORAGE_BASE_URL` | derived from `GRAPHQL_URL` | Origin used to turn relative image paths into full URLs |

For a local backend running in Docker, the Android emulator reaches your computer at `10.0.2.2`:

```bash
flutter run --dart-define=GRAPHQL_URL=http://10.0.2.2/graphql
```

---

## 🗺️ Project Structure

```text
GenesysMobile-2026/
├── lib/
│   ├── main.dart              App entry, theme and routes
│   ├── config/                API configuration (endpoint, image URL resolver)
│   ├── api/                   GraphQL client and query documents
│   ├── data/                  Repositories (catalog, auth, features)
│   ├── providers/             Riverpod providers for every data set
│   ├── models/                Card, Deck, Archetype, Guide, Article, TierList, ...
│   ├── pages/                 Screens (home, decks, cards, guides, quiz, profile, ...)
│   ├── widgets/               Reusable UI (grids, tiles, banners, HTML renderer, states)
│   └── utils/                 Text helpers
├── test/widget_test.dart      Smoke test
├── docs/                      PRD, BRD, Figma notes
└── android/ ios/ web/ windows/ macos/ linux/   Platform runners
```

---

## 🚀 Getting Started

**Requirements:** Flutter SDK with a Dart version that satisfies `pubspec.yaml` (`sdk: ^3.13.5`), plus Android Studio, Xcode, or a browser for the platform you want to run.

```bash
# 1. Install dependencies
flutter pub get

# 2. Check your setup
flutter doctor

# 3. Run the app (uses the production API by default)
flutter run

# Or pick a target
flutter run -d chrome
flutter run -d windows
```

Run the test:

```bash
flutter test
```

Build a release:

```bash
flutter build apk --release      # Android
flutter build web                # Web
```

> [!NOTE]
> For Android release builds, make sure `android/app/src/main/AndroidManifest.xml` declares the internet permission (it is already present in the debug and profile manifests):
>
> ```xml
> <uses-permission android:name="android.permission.INTERNET"/>
> ```

---

## 🔗 Related Project

This app is the mobile counterpart of the **Genesys Meta** website (Laravel and Filament), which manages the same decks, cards, guides, articles and tier lists.

---

## 📜 Credits

Card data and images originate from [YGOPRODeck](https://ygoprodeck.com). Yu-Gi-Oh! and its card artwork belong to Konami. This is a fan and educational project.

<div align="center">

**Made by Michael Cornelius Bong** · Informatics Engineering, Universitas Esa Unggul

</div>