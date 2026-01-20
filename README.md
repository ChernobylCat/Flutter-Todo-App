# Infinite Quasar - Flutter Todo App

> ✅ **Modern Flutter Todo Application** - A feature-rich task management app demonstrating Flutter best practices with clean architecture.

## 📋 Overview

Infinite Quasar is a Flutter-based todo application showcasing modern mobile development patterns including state management, local persistence, and responsive design across iOS, Android, and Web platforms.

---

## ✨ Features

- ✅ Create, edit, and delete tasks
- 📁 Organize tasks by categories
- 🔔 Due date reminders
- 🌙 Dark/Light theme support
- 📱 Responsive design (Mobile + Web)
- 💾 Local persistence

---

## 🛠️ Tech Stack

| Category | Technology |
|----------|------------|
| Framework | Flutter 3.x |
| Language | Dart |
| State Management | Provider/Riverpod |
| Local Storage | SQLite/Hive |
| Testing | Flutter Test |

---

## 📁 Project Structure

```
infinite-quasar/
├── lib/
│   ├── main.dart           # App entry point
│   ├── models/             # Data models
│   ├── screens/            # UI screens
│   ├── widgets/            # Reusable widgets
│   ├── services/           # Business logic
│   └── utils/              # Utilities
├── test/                   # Unit & widget tests
├── android/                # Android platform
├── ios/                    # iOS platform
├── web/                    # Web platform
├── docs/                   # Documentation
└── pubspec.yaml           # Dependencies
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.x+
- Dart SDK 3.x+
- Android Studio / Xcode (for mobile)

### Installation

```bash
# Navigate to project
cd infinite-quasar

# Get dependencies
flutter pub get

# Run on device
flutter run
```

### Commands

| Command | Description |
|---------|-------------|
| `flutter run` | Run on connected device |
| `flutter run -d chrome` | Run on web |
| `flutter build apk` | Build Android APK |
| `flutter build ios` | Build iOS app |
| `flutter test` | Run tests |

---

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test
flutter test test/models/todo_test.dart
```

---

## 📦 Dependencies

See `pubspec.yaml` for full list. Key dependencies:
- `flutter` - UI framework
- `provider` - State management
- `sqflite` / `hive` - Local database
- `intl` - Internationalization

---

## 📄 License
MIT
