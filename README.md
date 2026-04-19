# Ethbat Mobile App

Flutter client for the Ethbat authenticator system. This package implements:

- Firebase email/password registration and sign-in
- device bootstrap into Firestore (`Rusers`, `users`, `devices`)
- recent activity and pending challenge polling from the existing backend
- biometric-gated approve/deny flow
- QR / 6-digit website linking
- initial backup-code / recovery-key setup
- English / Arabic UI toggle

## Current Status

The app package now includes:

- `lib/` application code
- `android/` Flutter Android project files
- `android/app/google-services.json`
- a validated dependency lockfile from `flutter pub get`

## Finish Local Setup

1. Install Flutter and Android tooling.
2. Ensure `android/local.properties` points to your local Flutter SDK if `/tmp/flutter` is not valid on your machine.
3. From `mobile_app/`, run:

```bash
flutter pub get
flutter run
```

## Runtime Configuration

- Default backend base URL: `https://ethbat-backend.onrender.com/`
- Override at build time:

```bash
flutter run --dart-define=ETHBAT_API_BASE=https://your-backend.example.com/
```

## Important Notes

- Push-triggered challenge delivery is not fully wired on the backend yet, so the app also polls for pending challenges.
- Device registration currently writes directly to Firestore because the backend does not yet expose a production device bootstrap endpoint.
- Recovery regeneration and phone-transfer endpoints are still backend TODOs; the UI marks them as upcoming.
# Ethbat-FlutterAPP
