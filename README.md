# Children's Books App (Flutter + Firebase)

A Flutter **Android** app for browsing, "downloading", and uploading children's
books by **age group** (0–4, 4–8, 8–12) and **format** (Word `.docx` / PDF).

Uses **Firebase Auth** (login) and **Firestore** (catalog). It deliberately does
**not** use Firebase Storage — book files are bundled assets, "download" is
simulated into local storage, and uploaded files are kept on-device by design.

## Quick start

> Full step-by-step instructions (including the required interactive Firebase
> setup and the examiner login) are in **[USER_GUIDE.md](USER_GUIDE.md)**.

```powershell
# 1. Connect your own Firebase project (interactive — needs a browser login)
npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login
flutterfire configure          # select your project + the Android platform

# 2. Run
flutter pub get
flutter run
```

`flutterfire configure` generates `lib/firebase_options.dart` (the version in
the repo is a placeholder) and wires the Android Gradle config.

## Examiner login

- **Email:** `examiner@kidsbooks.com`
- **Password:** `Test123!`

(Create this user in **Firebase Console → Authentication → Users**, and enable
**Email/Password** sign-in first.)

## Structure

```
lib/
  main.dart                  # Firebase init + AuthGate (auth-state routing)
  models/book.dart
  data/book_repository.dart  # Firestore queries
  data/seed.dart             # one-time 12-book catalog seed (idempotent)
  services/auth_service.dart
  services/download_service.dart  # simulated download + local file resolution
  utils/validators.dart
  utils/format_visuals.dart
  screens/                   # login, register, home, book_list, upload_dialog
  widgets/                   # age_format_card, book_list_tile
assets/books/                # the 12 bundled book files (replace placeholders)
firestore.rules
firestore.indexes.json
```
