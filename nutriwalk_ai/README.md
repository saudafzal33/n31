# NutriWalk AI (Flutter) – MVP Starter Repo

This is a **launch-ready MVP starter** for **NutriWalk AI** with:

- AI meal photo upload (backend endpoint) + manual fallback
- Daily weight logging + 7-day moving average + plateau detection (14 days)
- Live step counting (pedometer fallback)
- Calorie → movement recommendation (Mifflin-St Jeor + simple walking model)
- Weekly intelligence (weekly deficit gate)
- Smart evening nudges (scheduled daily at 8:15 PM)
- **Encrypted local storage** (AES for files, key in Secure Storage)
- **Codemagic YAML** for GitHub builds

> Important: This repo is **mobile app only**. Backend (Node/Express + LogMeal) is referenced but not included.

---

## 1) What you need installed (local)

- Flutter SDK (stable)
- Android Studio (or Android SDK)

---

## 2) Run locally

```bash
flutter pub get
flutter run --dart-define=BACKEND_BASE_URL=http://10.0.2.2:3000
```

- `10.0.2.2` is Android Emulator's loopback to your PC.
- On a real phone, use your PC's LAN IP (example: `http://192.168.1.50:3000`).

---

## 3) Backend contract (what the app expects)

Endpoint:

`POST /v1/meals/analyze-upload` (multipart form-data)

Form field name: `image`

Response (example):

```json
{
  "items": [
    {"name":"Biryani","calories":600,"protein":18,"carbs":70,"fat":25,"confidence":0.86}
  ]
}
```

If your backend is not running, use **Manual add** in the Meals tab.

---

## 4) Codemagic (GitHub CI/CD)

This repo includes `codemagic.yaml` in the root.

### Steps

1. Push this folder to GitHub.
2. In Codemagic, add the repo.
3. Create an environment group called **android_signing** containing:

- `CM_KEYSTORE` (base64 encoded keystore file)
- `CM_KEYSTORE_PASSWORD`
- `CM_KEY_ALIAS`
- `CM_KEY_PASSWORD`

4. In workflow variables, set:

- `BACKEND_BASE_URL` (your API base URL)

5. Build with workflow `android-release`.

Artifacts:
- `.aab` is produced for Play Store upload.

---

## 5) Project structure

```
lib/
  engines/      (weekly engine, nudge logic, plateau detector, learning)
  models/       (meal, weight, behavior)
  screens/      (dashboard, meals, weight, insights, settings)
  services/     (meal upload, pedometer steps, notifications)
  storage/      (encrypted local store)
  utils/        (config, ids, theme)
```

---

## 6) Health Connect (Android) upgrade

Currently the app uses **pedometer fallback**. For Health Connect:

- Add a Health Connect compatible plugin
- Add Android permissions + manifest entries
- Replace `StepService` with Health Connect reads + aggregation

---

## 7) Privacy

- Local data is stored as encrypted files in app documents directory.
- AES key is stored in secure storage.

---

## 8) Known MVP limitations (intentional)

- No login/cloud sync
- No background step persistence (steps are live only)
- Nudges are scheduled daily, but condition-checking is not fully background yet

---

## License

Private MVP starter.


## Codemagic CI/CD (Quick Start)

This repo includes a root `codemagic.yaml` with two workflows:

- **android-debug** (runs on push to `main`) -> builds `app-debug.apk`
- **android-release** (manual) -> builds signed `app-release.aab`

### 1) Debug workflow (no signing)
Push to `main` and run **android-debug**. Artifacts:
- `build/app/outputs/flutter-apk/app-debug.apk`

### 2) Release workflow (signed AAB)
Create a Codemagic **Environment Group** named: `android_signing` with:

- `CM_KEYSTORE` (base64 of your `.jks`)
- `CM_KEYSTORE_PASSWORD`
- `CM_KEY_ALIAS`
- `CM_KEY_PASSWORD`

Then run **android-release** manually. Artifact:
- `build/app/outputs/bundle/release/app-release.aab`

### Backend URL
Set `BACKEND_BASE_URL` in Codemagic or edit `codemagic.yaml`.
