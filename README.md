# 🌍 GeoPoll App

A powerful and user-friendly **Flutter** app that lets users create, vote, and discover location-based polls. The app supports real-time syncing with **Firebase**, secure authentication, and media management via **Cloudinary**.

# Features
* **Create & Vote on Polls**
    * Users can create their own polls with options and images hosted on **Cloudinary**.
    * Real-time voting and data updates powered by **Cloud Firestore**.
* **Location-Based Services**
    * Uses **Flutter location libraries** to determine user coordinates.
    * Features location-based poll discovery within a specific radius for better community engagement.
* **Firebase Backend**
    * Secure **Firebase Authentication** for user accounts.
    * Cloud Firestore for real-time database management and poll results.


# Project Structure
* `lib/`: Main application logic and UI screens.
* `lib/services/`: Firebase, Cloudinary, and Location Service integrations.
* `android/`: Native Android configurations (Google Services).
* `images/`: Local assets and icons used in the app.

# Setup Guide
1. **Prerequisites**
    * Flutter SDK installed.
    * Firebase project with **Firestore** & **Authentication** enabled.
    * Cloudinary account for media storage.
2. **Installation**
    * Run `flutter pub get` to install dependencies.
    * Add your `google-services.json` to `android/app/`.
3. **Run the App**
    * Run `flutter run` on your emulator or physical device.

---
**Developed by Dana Alamm** 💻
