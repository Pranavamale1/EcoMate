# 🌿 Eco-Mate: AI-Powered Waste Management App

![Eco-Mate Banner](https://via.placeholder.com/1200x400.png?text=Eco-Mate+|+Recycle+Smart,+Live+Green)
[![Flutter](https://img.shields.io/badge/Made%20with-Flutter-02569B?style=for-the-badge&logo=flutter)](https://flutter.dev/)
[![TensorFlow](https://img.shields.io/badge/AI%20Model-TensorFlow%20Lite-FF6F00?style=for-the-badge&logo=tensorflow)](https://www.tensorflow.org/lite)
[![Firebase](https://img.shields.io/badge/Backend-Firebase-FFCA28?style=for-the-badge&logo=firebase)](https://firebase.google.com/)
[![License](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)](./LICENSE)

**Eco-Mate** is a smart, gamified mobile application designed to revolutionize how we handle waste. Using on-device AI, it instantly identifies waste types, provides correct disposal instructions, and rewards users for eco-friendly actions.

> *"Small acts, when multiplied by millions of people, can transform the world."*

---

## 🚀 Key Features

### 📸 **AI Waste Scanner**
- **Instant Recognition:** Uses a custom **MobileNetV2** model to classify waste into 10+ categories (Plastic, Metal, Paper, E-Waste, etc.) in real-time.
- **Offline Capable:** Powered by **TensorFlow Lite**, ensuring scanning works even without an internet connection.
- **Smart Safety Logic:** Automatically detects ambiguous items (like shiny paper vs. metal) to ensure safe disposal advice.

### 🌍 **Smart Disposal Guide**
- **Bin Guidance:** Tells you exactly which bin to use (🔵 Blue for Dry, 🟢 Green for Wet, 🔴 Red for Hazardous).
- **E-Waste Special Handling:** Provides specific safety instructions for batteries, mobiles, and laptops (e.g., "Tape terminals," "Factory reset").

### 🗺️ **Recycling Center Locator**
- **GPS Integration:** One-tap navigation to the nearest relevant recycling center based on the scanned item type.
- **Context Aware:** Scanned a battery? It finds an *E-Waste Drop-off*. Scanned a bottle? It finds a *Plastic Recycling Center*.

### 🏆 **Gamification & Impact**
- **Eco Score:** Earn points for every correct disposal verified by the app.
- **Carbon Footprint:** Tracks estimated CO₂ saved with every scan.
- **Levels:** Progress from "Eco Novice" to "Eco Warrior" as you build sustainable habits.

---

## 📱 App Screenshots

| Home Screen | AI Scanner | Impact Dashboard | Profile & History |
|:---:|:---:|:---:|:---:|
| <img src="https://via.placeholder.com/200x400?text=Home" width="200"> | <img src="https://via.placeholder.com/200x400?text=Scanner" width="200"> | <img src="https://via.placeholder.com/200x400?text=Dashboard" width="200"> | <img src="https://via.placeholder.com/200x400?text=Profile" width="200"> |

---

## 🛠️ Tech Stack

* **Frontend:** [Flutter](https://flutter.dev/) (Dart) - For a beautiful, cross-platform UI.
* **AI/ML:** [TensorFlow Lite](https://www.tensorflow.org/lite) - MobileNetV2 architecture trained in Python.
* **Backend:** [Firebase](https://firebase.google.com/) - Authentication, Firestore Database, and Cloud Storage.
* **APIs:** Google Maps (via Intent) for location services.
* **Design:** Glassmorphism UI elements, 3D buttons, and Lucide Icons.

---

## ⚙️ Installation & Setup

1.  **Clone the Repository**
    ```bash
    git clone [https://github.com/your-username/eco-mate.git](https://github.com/your-username/eco-mate.git)
    cd eco-mate
    ```

2.  **Install Dependencies**
    ```bash
    flutter pub get
    ```

3.  **Setup Firebase**
    * Create a Firebase project.
    * Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS).
    * Place them in `android/app/` and `ios/Runner/` respectively.

4.  **Run the App**
    ```bash
    flutter run
    ```

---

## 📂 Project Structure

```bash
lib/
├── main.dart              # Entry point
├── screens/               # All UI Screens (Home, Scan, Profile, etc.)
├── services/              # Logic Layer (AI Service, Waste Data, Disposal Logic)
├── widgets/               # Reusable Components (3D Buttons, Stat Cards)
assets/
├── labels.txt             # ML Model Labels
├── model.tflite           # TensorFlow Lite Model
└── images/                # App Assets
