# Children's Books App

A Flutter **Android** app for browsing, "downloading", and uploading children's
books, organized by **age group** (0–4, 4–8, 8–12) and **format** (Word `.docx` /
PDF). Each of the six built-in stories exists as both a `.docx` and a `.pdf`.
Login and registration use **Firebase Authentication**, and the book catalog
lives in **Cloud Firestore**.

## Prerequisites

- **Flutter SDK** installed (check with `flutter doctor`).
- An **Android device or emulator with internet access** — Authentication and
  Firestore are cloud services, so the app needs a connection to work.

## Installation & Run

```bash
git clone https://github.com/EdenKantor/ChildrenBooksApp.git
cd ChildrenBooksApp
flutter pub get
flutter run
```

Firebase is **already configured and committed** (`lib/firebase_options.dart`
and `android/app/google-services.json`), so there is **no Firebase setup to do** —
just run the app on a connected device/emulator with internet.

## Login

A ready-to-use account is provided:

- **Email:** `examiner@kidsbooks.com`
- **Password:** `Test123!`

You can also tap **Register** to create your own account (email + password). The
form validates the email format and that the password is at least 6 characters.

## Usage

1. **Log in** with the account above (or register a new one).
2. On the **Home** screen ("Choose your child's age"), tap a card. The **left**
   column is **Word**, the **right** column is **PDF**; the icons at the top are
   the format headers.
3. In the **book list**, tap **GET** to start a (simulated) download. A progress
   ring animates with a **stop** button to cancel it.
4. When the download finishes the button becomes **OPEN**; tap it to view the
   file. Files open in the device's **default viewer app**, so a PDF / Word
   viewer must be installed.
5. Tap **Upload Book** to add your own `.pdf` / `.docx` to the current list:
   pick a file, enter a title, and confirm — the new book appears immediately,
   already showing **OPEN**.
6. Tap the **logout** icon (top-right of Home) to sign out.

Input is validated with clear feedback: empty/invalid email or short password
show inline messages, wrong credentials show "Email or password is incorrect,"
and a failed download/open/upload shows a short message.

## Design notes & tech stack

This app intentionally **does not use Firebase Storage** (Cloud Storage requires
the paid Blaze plan). Instead, per the course guidance:

- **Cloud Firestore** holds the **book catalog / metadata**.
- **Firebase Authentication** handles **login / registration**.
- The **book files are bundled as app assets**. "Download" (GET) is *simulated* —
  it animates a progress ring and copies the bundled file into the device's local
  storage; "OPEN" opens that local copy.
- **Uploaded files are stored locally on the device** (only their metadata goes
  to Firestore), so an uploaded book opens on the device that created it. The six
  built-in books work on any device.

**Tech stack**

- **Flutter** (Material 3) / **Dart**
- **Firebase Authentication** — email/password login
- **Cloud Firestore** — book catalog / metadata
- `path_provider`, `open_filex`, `file_picker` — local storage, opening files, upload picking
- State management: plain `StatefulWidget` + `setState` with small service classes
  (`AuthService`, `BookRepository`, `DownloadService`)

## Project structure

```
lib/
  main.dart                       # Firebase init + AuthGate (auth-state routing)
  models/book.dart
  data/book_repository.dart       # Firestore queries
  data/seed.dart                  # one-time 12-book catalog seed (idempotent)
  services/auth_service.dart
  services/download_service.dart  # simulated download + local file resolution
  utils/validators.dart
  utils/format_visuals.dart
  screens/                        # login, register, home, book_list, upload_dialog
  widgets/                        # age_format_card, book_list_tile
assets/
  books/                          # the 12 bundled book files
  covers/                         # book cover thumbnails
  ages/                           # age-group images for the home cards
firestore.rules
firestore.indexes.json
```
