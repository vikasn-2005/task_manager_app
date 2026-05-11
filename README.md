# TaskFlow — Flutter Task Manager App

A full-featured Flutter task manager app built with Firebase Authentication, Cloud Firestore, and REST API integration.

---

## 📱 Screenshots

| Login | Sign Up | Home |
|:---:|:---:|:---:|
| ![Login](screenshots/login_screen.png) | ![Sign Up](screenshots/signup_screen.png) | ![Home](screenshots/home_screen.png) |

| Pending Tasks | Completed Tasks | Add Task |
|:---:|:---:|:---:|
| ![Pending](screenshots/pending_task_screen.png) | ![Completed](screenshots/completed_task_screen.png) | ![Add Task](screenshots/add_task_screen.png) |

| Sign Out |
|:---:|
| ![Sign Out](screenshots/signOut_tab.png) |

---

## ✨ Features

- 🔐 **User Authentication** — Sign Up, Login, Logout via Firebase Auth
- ✅ **Task Management** — Add, Edit, Delete, Mark Complete via Firestore
- 💡 **Daily Quote** — Motivational quote from REST API (changes every day)
- 📊 **Stats Dashboard** — Real-time Total / Pending / Done count
- 🗂 **Filter Tabs** — View All / Pending / Completed tasks
- 👆 **Swipe Actions** — Swipe left to Edit or Delete tasks
- 📋 **Form Validation** — All inputs validated before submission
- ⚠️ **Error Handling** — User-friendly error messages throughout
- 📱 **Android & iOS** — Fully supported on both platforms

---

## 🛠 Tech Stack

| Technology | Usage |
|---|---|
| Flutter & Dart | UI framework |
| Firebase Authentication | User login / signup / logout |
| Cloud Firestore | Real-time task storage |
| REST API (quotable.io) | Daily motivational quote |
| SharedPreferences | Local quote caching |
| flutter_slidable | Swipe to edit/delete |
| google_fonts | Poppins typography |

---

## 🗂 Project Structure

```
lib/
├── main.dart
├── firebase_options.dart         # Auto-generated (not committed)
├── models/
│   ├── task_model.dart           # Task data model
│   └── quote_model.dart          # Quote data model
├── services/
│   ├── auth_service.dart         # Firebase Authentication
│   ├── task_service.dart         # Firestore CRUD
│   └── quote_service.dart        # REST API + local caching
├── screens/
│   ├── auth_wrapper.dart         # Auth state router
│   ├── login_screen.dart         # Login UI
│   ├── signup_screen.dart        # Sign Up UI
│   ├── home_screen.dart          # Dashboard + task list
│   └── task_form_screen.dart     # Add / Edit task form
├── widgets/
│   ├── custom_button.dart        # Reusable button
│   ├── quote_card.dart           # Daily quote card
│   └── task_card.dart            # Swipeable task item
└── utils/
    ├── app_theme.dart            # Colors, fonts, theme
    └── validators.dart           # Form validation
```

---

## 🚀 Setup & Installation

### Prerequisites

Make sure you have the following installed:

- [Flutter SDK](https://docs.flutter.dev/get-started/install) >= 3.0.0
- [Dart SDK](https://dart.dev/get-dart) >= 3.0.0
- [Firebase CLI](https://firebase.google.com/docs/cli) — `npm install -g firebase-tools`
- Android Studio / Xcode (for emulator or device)
- A Google account

---

### Step 1 — Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/task_manager_app.git
cd task_manager_app
```

---

### Step 2 — Install Dependencies

```bash
flutter pub get
```

---

### Step 3 — Firebase Setup

#### a) Create a Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **Add Project** → name it (e.g. `task-manager-app`) → **Create**

#### b) Enable Email/Password Authentication
1. Go to **Authentication** → **Get started**
2. Click **Sign-in method** → Enable **Email/Password** → **Save**

#### c) Create Firestore Database
1. Go to **Firestore Database** → **Create database**
2. Select **Start in test mode** → choose a region → **Enable**

#### d) Add Firestore Security Rules
Go to **Firestore Database → Rules** and paste:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /tasks/{taskId} {
      allow read, write: if request.auth != null
                         && request.auth.uid == resource.data.userId;
      allow create: if request.auth != null
                    && request.auth.uid == request.resource.data.userId;
    }
  }
}
```

Click **Publish**.

#### e) Connect Firebase to Flutter

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Login to Firebase
firebase login

# Configure Firebase for this project
flutterfire configure
```

Select your Firebase project when prompted. This auto-generates `lib/firebase_options.dart`.

---

### Step 4 — Run the App

```bash
# Run on connected device or emulator
flutter run

# Run on specific platform
flutter run -d android
flutter run -d ios
```

---

### Step 5 — Build Release (Optional)

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS (Mac only)
flutter build ipa --release
```

---

## 🔥 Firestore Data Structure

```
tasks (collection)
  └── {taskId} (document)
        ├── title        : String
        ├── description  : String
        ├── date         : Timestamp
        ├── status       : "pending" | "completed"
        ├── userId       : String  (Firebase Auth UID)
        └── createdAt    : Timestamp
```

---

## 🔐 Security Notes

The following files contain sensitive keys and are excluded from version control via `.gitignore`:

```
lib/firebase_options.dart
android/app/google-services.json
ios/Runner/GoogleService-Info.plist
```

Anyone cloning this repo must run `flutterfire configure` with their own Firebase project.

---

## 📦 Dependencies

```yaml
firebase_core: ^3.6.0
firebase_auth: ^5.3.1
cloud_firestore: ^5.4.3
http: ^1.2.2
shared_preferences: ^2.3.2
intl: ^0.19.0
google_fonts: ^6.2.1
flutter_slidable: ^3.1.1
```

---

## 👨‍💻 Author

**Vikas Nishad**
- GitHub: vikasn-2005(https://github.com/vikasn-2005/task_manager_app)

---

## 📄 License

This project is for educational/assignment purposes.