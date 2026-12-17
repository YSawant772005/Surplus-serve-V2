# SurplusServe 🍲

**Real-time surplus-food redistribution.** Donors post leftover food from events, kitchens and restaurants; nearby NGOs are notified instantly, pickup is coordinated on a live map, and every completed pickup becomes measurable social impact.

> Built as a cross-platform Flutter app with Firebase + a small Flask delivery service.

---

## 🎯 The problem

Weddings, events and restaurants discard large amounts of edible food every day, while nearby NGOs often never hear about it in time. There is no fast, trusted, location-aware bridge between the two sides.

## 💡 The 60-second demo

1. **Donor** posts surplus food: photo, quantity, expiry time, pickup location.
2. **NGOs within range** get a push notification with distance and a one-tap accept.
3. On accept, a **delivery request** is created and shown on a live tracking screen.
4. **Donor + NGO chat** to coordinate the handover; maps give navigation.
5. Pickup is marked complete → **Impact** page updates: meals saved, kg diverted, CO₂ avoided.

That is the whole story: **post → match → pickup → measure**.

---

## ✨ Features

### 📱 Flutter app
- Firebase Auth (email/password, Google, Apple) + role-based profile setup
- Donation posting with location, images, expiry and serving capacity
- Real-time Firestore streams for available/accepted donations
- FCM push notifications + in-app notification centre
- In-app chat between donor and NGO
- Google Maps navigation and delivery tracking
- Browse, history, leaderboard and impact-statistics screens
- Reusable widget kit + shared `AppTheme` (Material 3)

### ☁️ Backend
- Firebase Auth, Cloud Firestore, Firebase Storage, FCM
- Flask delivery API (`/api/delivery/request`, `/api/delivery/assign`)
- Google Maps Distance Matrix with a Haversine fallback

---

## 🏗️ Architecture

```
Flutter app  ──► Firebase Auth / Firestore / Storage / FCM
     │
     └──► Flask delivery API ──► Firestore `deliveries` ──► live tracking
```

---

## 🚀 Quick start

### 1. Clone and add keys

```bash
git clone https://github.com/Harsh280705/Surplus_Serve_NGO_App.git
cd Surplus_Serve_NGO_App
cp .env.example .env
```

Fill in `.env` locally (it is git-ignored):

```env
GOOGLE_MAPS_API_KEY=your_real_key
FIREBASE_CREDENTIALS=serviceAccountKey.json
```

Also add (both git-ignored):
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`
- `android/local.properties` → `GOOGLE_MAPS_API_KEY=...`

### 2. Run the app

```bash
flutter pub get
flutter run
```

### 3. Run the delivery API (optional, for assignment flow)

```bash
pip install -r app/requirements.txt
flask --app app run --debug
```

---

## 🎮 Demo mode (no Firebase/Postgres needed)

On the `demo-login` branch, open the app in Chrome and tap **Enter Demo Mode**.

You get a guided two-sided walkthrough:

- **Donor view** — post surplus food in four fields.
- **NGO view** — accept nearby food and mark pickup delivered.
- **Shared tally** — posted / accepted / pending / delivered always match on both sides.
- **Fake live map** — tappable pins with availability popups, no API key required.
- **Notification bell** — every post, accept and delivery fires an in-app notification.

```bash
git checkout demo-login
flutter pub get
flutter run -d chrome
```

---

## ✅ Polish checklist

- `flutter analyze` is clean of deprecation/print warnings
- `.env` has a tracked `.env.example` template; secrets stay out of git
- FCM token is only printed in debug builds
- Global `AppTheme` is used instead of an inline theme
- README documents the actual demo flow and startup commands

---

## 🙏 Credits & usage

**SurplusServe V2 is maintained by [Yash Sawant (YSawant772005)](https://github.com/YSawant772005).**

It builds on the original SurplusServe published at
[Harsh280705/Surplus_Serve_NGO_App](https://github.com/Harsh280705/Surplus_Serve_NGO_App),
developed by a team of four. That original license allows educational and
non-commercial use with proper credit, so the credit is preserved here.

Original demo video: https://drive.google.com/drive/folders/1Hwivv2gvAG4cRjKwgy75uTVgWhD-8EpC?usp=drive_link
