# Rolodex

A polished, iOS-inspired contact management application built with Flutter. This project serves as a robust Proof of Concept (PoC) for an adaptive, cross-platform app following the Cupertino design system.

## 📱 Features

- **iOS Aesthetic**: Strictly adheres to the Cupertino design language for a premium, native feel.
- **Adaptive Layout**: Seamlessly transitions between a mobile-first navigation stack and a desktop-class sidebar/detail view.
- **Contact Management**: Create, view, edit, and delete contacts with support for first names, middle names, last names, phones, and emails.
- **Photo Selection**: Pick and persist local photos for contact avatars using `image_picker`.
- **Offline First**: Full local persistence using `sqflite` (SQLite) with a robust migration system.
- **Global Error Handling**: Centralized UI error notifications using Riverpod, presented via Cupertino alerts.
- **Advanced Logging**: Integrated file-based logging system that persists logs to the device for easier debugging.

## 🏗️ Technical Stack

- **Framework**: Flutter (Dart)
- **State Management**: [Riverpod](https://riverpod.dev/) (using modern `Notifier` and `AsyncNotifier` APIs).
- **Dependency Injection**: [GetIt](https://pub.dev/packages/get_it) for service locator pattern.
- **Local Storage**: `sqflite` for mobile/desktop.
- **Logging**: `logger` + `path_provider` for persistent file logs.
- **Testing**: Built-in Unit Tests for domain models and business logic.

## 📂 Project Structure

```text
lib/
├── data/           # Models, Notifiers, and Business Logic
├── db/             # Database Helper and Migrations
├── screens/        # Cupertino UI Components & Adaptive Layouts
├── services/       # Infrastructure services (Logging, Image Picking)
├── theme/          # Design system and styling constants
└── di.dart         # Service Locator initialization
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (latest stable)
- Dart SDK

### Installation

1.  **Clone the repository**:
    ```bash
    git clone <repository-url>
    cd rolodex
    ```

2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```

3.  **Run the application**:
    ```bash
    flutter run
    ```

### Running Tests

Execute the unit test suite to verify business logic:
```bash
flutter test
```

## 📝 Recent Improvements

- **Refactored State Management**: Migrated from legacy `StateNotifier` to modern `Notifier` for better performance and type safety.
- **Robustness**: Fixed critical crashes related to empty contact names using safe string index handling.
- **Persistence**: Implemented local file logging to `app_logs.txt` for production troubleshooting.
- **Infrastructure**: Established a clean DI layer for better testability and modularity.

---
*Built with ❤️ using Flutter and Cupertino.*
