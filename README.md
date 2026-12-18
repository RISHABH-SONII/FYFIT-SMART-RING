<div align="center">

<img src="assets/images/ringImage.png" alt="FYFIT Smart Ring" width="140" />

# FYFIT — Smart Ring

**Smart Ring For Smart Thinker**

[![Flutter](https://img.shields.io/badge/Flutter-3.29.3%20(FVM)-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.6.0-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![GetX](https://img.shields.io/badge/State%20Management-GetX-8A2BE2)](https://pub.dev/packages/get)
[![Firebase](https://img.shields.io/badge/Backend-Firebase-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![Android](https://img.shields.io/badge/Android-Min%20SDK%2026%20%7C%20Target%2034-3DDC84?logo=android&logoColor=white)](https://developer.android.com)

A Flutter companion application for the **FYFIT Smart Ring** that connects over Bluetooth Low Energy (BLE) to track daily fitness, heart rate, sleep, and activity history, backed by local SQLite storage and Firebase.

</div>

---

## ✨ Features

- **Bluetooth Low Energy (BLE) Ring Sync**
  - Scan, pair, and manage connections with the Smart Ring via `BLEService` (`MethodChannel('com.smartring.smartring/ble')`) and native Android BLE service (`SampleBleService`).
  - Live connection status and ring battery level monitoring (`based_battery_indicator`).
- **Health & Fitness Dashboard**
  - Real-time tracking for **Steps**, **Calories (`kCal`)**, **Distance**, **Active Duration**, **Heart Rate**, and **Sleep Time**.
  - Interactive radial progress indicators and sleep/activity charts powered by `syncfusion_flutter_charts`.
- **Activity History & Offline Storage**
  - Persists user activity records (`STEPS`, `CALORIES`, `DURATION`, `TIMESTAMP`) locally in SQLite (`smartRing.db` via `sqflite`).
- **Authentication & Cloud Content**
  - Email/account authentication and user sessions via **Firebase Auth** (`firebase_auth`).
  - Dynamic featured ads and recommended products fetched from **Cloud Firestore** (`cloud_firestore`), with external product links opened via `url_launcher`.
- **Profile & Avatar Customization**
  - Editable user profile (height, weight, personal details) and customizable avatar using `fluttermoji`.

---

## 🏗️ Architecture & Project Structure

The app follows a modular **GetX** architecture (`Page` / `Controller` / `Binding`) combined with dedicated service and persistence layers:

```text
lib/
├── main.dart                          # App entry point, Firebase init, GetMaterialApp & global bindings
├── firebase_options.dart              # FlutterFire generated Firebase configuration
└── app/
    ├── app_service/
    │   ├── ble_service.dart           # GetxService managing BLE MethodChannel, metrics & sync state
    │   └── service_manager.dart       # Background/app service lifecycle manager
    ├── app_widget/                    # Reusable UI components (charts, cards, bottom nav, buttons)
    ├── database_helper/
    │   ├── database_helper.dart       # SQLite schema & CRUD for userActivities (smartRing.db)
    │   └── db_service.dart            # Database service wrapper
    ├── extension/                     # Widget & UI extensions
    ├── model/
    │   └── fitness_metrics_calculator.dart
    ├── modules/                       # Feature modules (GetX views, controllers & bindings)
    │   ├── splash_screen_module/
    │   ├── login_screen_module/
    │   ├── signup_screen_module/
    │   ├── b_l_e_splash_screen_module/
    │   ├── b_l_e_screen_module/
    │   ├── dash_board_screen_module/  # Home, History, Store/Ads & Profile tabs
    │   └── edit_avtar_screen/
    ├── routes/                        # Route names & GetPage definitions
    ├── theme/                         # AppColors, typography & ThemeData
    ├── translations/                  # Localization strings
    └── utils/                         # Connectivity, SharedPreferences, Firebase & string helpers
```

---

## 🛠️ Tech Stack

| Category | Packages / Technologies |
| :--- | :--- |
| **Framework** | Flutter `3.29.3` (managed via `.fvmrc`), Dart `^3.6.0` |
| **State & Routing** | `get` (`^4.7.2`) |
| **BLE & Permissions** | `flutter_blue_plus`, `permission_handler`, Native Android `MethodChannel` (`SampleBleService`) |
| **Backend & Auth** | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage` |
| **Local Storage** | `sqflite` (`smartRing.db`), `shared_preferences` |
| **Charts & UI** | `syncfusion_flutter_charts`, `google_fonts`, `fluttermoji`, `awesome_dialog`, `bot_toast`, `flutter_spinkit`, `based_battery_indicator` |
| **Utilities** | `connectivity_plus`, `intl`, `url_launcher`, `vibration`, `flutter_rounded_date_picker` |

---

## 🚀 Getting Started

### Prerequisites

- **FVM** (recommended — project is pinned to Flutter **`3.29.3`** in `.fvmrc`) or Flutter SDK `3.29.3+`
- **Java 17** (for Android Gradle builds; `compileSdk 35`, `minSdk 26`, `targetSdk 34`, Gradle `8.10.2`)
- **Android Studio / Xcode** for running on a physical device (BLE scanning requires a physical device)
- **Firebase configuration**: `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist`

### Installation & Running

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd smart_ring
   ```

2. **Install dependencies**
   ```bash
   fvm flutter pub get
   ```

3. **Run the app on a connected device**
   ```bash
   fvm flutter run
   ```

4. **Build a debug APK**
   ```bash
   fvm flutter build apk --debug
   ```

---

## 📦 Download APK (Preview & Review)

- **Android Release APK**: [Download FYFIT Smart Ring APK](https://drive.google.com/file/d/1y5oWwbI5ihz3jyuY1yiG2BF6Z-sWCCJN/view?usp=sharing)

---

## 📱 Android Native Notes

- **Application ID / Package**: `com.smartring.smartring`
- **Permissions** (`AndroidManifest.xml`): `INTERNET`, `BLUETOOTH`, `BLUETOOTH_ADMIN`, `BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`, `ACCESS_COARSE_LOCATION`, `ACCESS_FINE_LOCATION`
- **Native Modules** (`android/app/src/main/java/com/smartring/smartring/`): Includes `MainActivity`, `SampleBleService`, `EcgTestActivity`, `DialMarketActivity`, and `FactoryModeTestActivity`.

---

<div align="center">
  <sub>Built with Flutter &amp; GetX • Version <code>1.1.0+2</code></sub>
</div>
