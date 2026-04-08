# Smart Task Manager (Offline-First)

A production‑grade Flutter mobile app that demonstrates clean architecture, robust state management, and a polished offline‑first experience.  
Tasks are stored locally with Hive, synchronised with a mock API when connectivity returns, and conflicts are resolved using a last‑write‑wins strategy.

![Flutter](https://img.shields.io/badge/Flutter-3.22+-blue.svg)
![Riverpod](https://img.shields.io/badge/Riverpod-2.4+-green.svg)
![Hive](https://img.shields.io/badge/Hive-2.2+-orange.svg)

---

## ✨ Features

- **Offline‑first** – Create, read, update, and delete tasks without an internet connection.
- **Automatic sync** – Queues changes while offline and syncs when connectivity is restored.
- **Conflict resolution** – Uses `updatedAt` timestamps (last‑write‑wins) to resolve conflicts.
- **Clean UI** – Material 3 design with light/dark themes, animations, and empty states.
- **Sort & filter** – Filter by completion status, sort by date, title, or status.
- **Pull‑to‑refresh** – Manually trigger sync and reload.
- **Haptic feedback** – Subtle vibrations on task toggle and delete.
- **Fully tested** – Unit tests for entities, models, repository, and sync service.

---

## 🧱 Tech Stack

| Layer        | Technology                                                                 |
|--------------|----------------------------------------------------------------------------|
| **Frontend** | Flutter (Dart)                                                             |
| **State**    | Riverpod 2.0 (`AsyncNotifier`, `Notifier`, `Provider`)                    |
| **Local DB** | Hive (NoSQL, fast, type‑safe)                                              |
| **Sync**     | Mock REST API (simulated delay), `connectivity_plus`, custom sync queue    |
| **Architecture** | Clean Architecture (presentation, domain, data layers)               |
| **Testing**  | `flutter_test` + `mocktail`                                               |

---

## 📁 Project Structure (Clean Architecture)

```
lib/
├── core/
│   ├── constants/
│   ├── services/
│   ├── themes/
│   └── providers/
├── data/
│   ├── models/
│   ├── datasources/
│   └── repositories/
├── domain/
│   ├── entities/
│   └── repositories/
└── presentation/
    ├── providers/
    ├── screens/
    └── widgets/

test/
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.22.0)
- Dart (>=3.4.0)
- Android Studio / VS Code with Flutter extensions

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/yourusername/smart_task_manager.git
cd smart_task_manager
```

2. **Get dependencies**
```bash
flutter pub get
```

3. **Run code generator**
```bash
dart run build_runner build
```

4. **Run the app**
```bash
flutter run
```

> Note: Uses a mock API. Replace with real backend if needed.

---

## 🔧 Testing

```bash
flutter test
```

---

## 📱 Usage

### Offline Mode
- Turn off internet
- Create/edit/delete tasks locally
- Changes stored in sync queue

### Online Mode
- Auto sync when internet returns
- Push local changes
- Pull remote updates
- Resolve conflicts (last-write-wins)

### Features
- Manual sync button
- Dark/light mode toggle
- Filter & sort tasks
- Pull-to-refresh

---

## 🧠 Architecture Highlights

### Offline‑First
- Local writes first (Hive)
- Queue operations if offline
- Sync later automatically

### Conflict Resolution
- Uses `updatedAt`
- Newest update wins

### State Management
- Riverpod AsyncNotifier
- Clean dependency injection

---

## 🛠️ Customisation

- Replace mock API with real backend
- Add authentication
- Integrate push notifications

---

## 📦 Build

```bash
flutter build apk --release
```

```bash
flutter build ios --release
```

---

## 🤝 Contributing

Pull requests are welcome.

---

## 📄 License

MIT License

---

## 🙏 Acknowledgements

- Riverpod
- Hive
- Mocktail

---

Built with ❤️ by Yahaya
