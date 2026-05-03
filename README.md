# 🚦 TrafficSense

> **Real-time hyperlocal traffic alert system for Kerala, India**

TrafficSense is a community-driven Flutter application that lets users report and discover live traffic incidents — accidents, jams, police checkpoints, roadblocks, floods, and construction — directly on an interactive map. Built for Kerala roads, powered by Firebase, and designed with a sleek dark-first UI.

---

## ✨ Features

### 🗺️ Live Map
- Interactive OpenStreetMap (via `flutter_map`) — no API key or billing required
- Real-time incident markers colour-coded by alert type
- Dark mode map rendering
- Zoom, pan, and "locate me" controls

### 🚨 Community Alerts
- **6 incident types** — Accident · Traffic Jam · Police · Roadblock · Flood · Construction
- **Severity levels** — Minor → Low → Moderate → High → Critical
- **Community voting** — "Still There" / "Cleared" buttons on every alert
- Auto-expiry: alerts expire after 2 hours or when community votes it clear
- Credibility scoring based on reporter trust + upvotes + verifications

### 📍 Location Awareness
- Automatic GPS tracking via `geolocator`
- Reverse geocoding to show current road/area name
- Nearby alerts sorted by distance (within 10 km radius)

### 📢 Reporting
- One-tap incident reporting from anywhere in the app
- Choose type, set severity (slider), add optional description & photo
- Report is instantly pinned to your GPS location and submitted to Firebase

### 🔔 Notifications
- Firebase Cloud Messaging (FCM) for push notifications
- Critical alert badge count on the Alerts nav tab

### 👤 User Profiles
- Trust score system that rewards accurate reporters
- Total reports, verified reports, and activity history

### 🌙 Dark / Light Mode
- Full dark and light theme support with one-tap toggle
- Persistent across sessions via shared preferences

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | Flutter (Dart) |
| **Map** | `flutter_map` + OpenStreetMap |
| **Backend** | Firebase Firestore (real-time stream) |
| **Auth** | Firebase Authentication |
| **Push Notifications** | Firebase Cloud Messaging |
| **Storage** | Firebase Storage |
| **Location** | `geolocator` + `geocoding` |
| **State Management** | `provider` |
| **UI** | `flutter_animate`, `shimmer`, `lottie`, `google_fonts` |
| **Utilities** | `timeago`, `uuid`, `image_picker`, `shared_preferences` |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK `^3.11.4`
- A Firebase project with Firestore, Auth, FCM, and Storage enabled
- Chrome (for web) or an Android/iOS device

### 1. Clone the repo
```bash
git clone https://github.com/yourusername/trafficsense.git
cd trafficsense
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Configure Firebase
- Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
- Run `flutterfire configure` to generate `firebase_options.dart`
- Enable **Firestore**, **Authentication**, **FCM**, and **Storage**

### 4. Firestore Rules (example)
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /alerts/{alertId} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

### 5. Run the app
```bash
# Web (Chrome)
flutter run -d chrome

# Android
flutter run -d android

# iOS
flutter run -d ios
```

---

## 📁 Project Structure

```
lib/
├── core/
│   ├── providers/      # AppProvider (state management)
│   ├── services/       # FirebaseService, MockDataService
│   ├── theme/          # AppColors, typography
│   ├── constants/      # App-wide constants
│   └── utils/          # Helper utilities
├── models/
│   ├── alert_model.dart
│   └── user_model.dart
├── screens/
│   ├── home/           # Main shell + Map tab
│   ├── alerts/         # Alerts list with filters + tabs
│   ├── report/         # Incident reporting sheet
│   ├── profile/        # User profile & stats
│   ├── auth/           # Login / sign-up
│   └── splash/         # Splash screen
└── widgets/
    ├── map/            # TrafficMapView (flutter_map)
    ├── alerts/         # AlertCard, AlertDetailPanel, AlertBottomSheet
    └── common/         # Shared UI components
```

---

## 🎨 Alert Types & Colors

| Type | Color | Icon |
|---|---|---|
| 🔴 Accident | `#FF1744` | Car crash |
| 🟠 Traffic Jam | `#FF6D00` | Traffic light |
| 🔵 Police | `#2979FF` | Police badge |
| 🟣 Roadblock | `#AA00FF` | Block |
| 🟡 Construction | `#FFAB00` | Hard hat |
| 🩵 Flood | `#00B0FF` | Water |

---

## 🤝 Contributing

1. Fork the repository
2. Create your branch: `git checkout -b feature/your-feature`
3. Commit your changes: `git commit -m 'Add some feature'`
4. Push to the branch: `git push origin feature/your-feature`
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License.

---

> Built with ❤️ for the roads of Kerala, India.
