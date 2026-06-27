# Children's Books App — User Guide & Run Instructions

> Paste this into your Word deliverable, add screenshots where indicated, and
> fill in the submitter details at the bottom.

---

## 1. What the app does

A Flutter Android app for browsing, "downloading", and uploading children's
books, organized by **age group** (0–4, 4–8, 8–12) and **file format**
(Word `.docx` / PDF). Each of the 6 stories exists in both formats (12 files).

- **Login / Register** with email + password (Firebase Authentication).
- **Home** — choose an age group in Word or PDF.
- **Book list** — each book shows **GET** → an animated **download** progress
  ring (with a **stop** button) → **OPEN** (opens in the device's viewer).
- **Upload Book** — add your own `.pdf`/`.docx` to the current list.

### Important design note (please read)
Per the course advisor's instruction, the app **does not use Firebase Storage**
(Cloud Storage now requires the paid Blaze plan). Instead:

- The **book catalog/metadata** is stored in **Firestore** (free), and
  **login** uses **Firebase Auth** (free).
- The **actual book files** are bundled with the app as assets. "Download" is
  **simulated** — it animates progress and copies the bundled file into the
  device's local storage, then "OPEN" opens that local copy.
- **Uploaded files are stored locally on the device by design** (the metadata
  goes to Firestore, but the file itself is not uploaded to any cloud blob),
  because Storage is intentionally not used.

---

## 2. One-time setup (required before the app will run)

The project is fully coded, but it must be connected to **your own** Firebase
project. These steps need an interactive Google login / browser and cannot be
automated.

### 2.1 Create the Firebase project & enable services
1. Go to <https://console.firebase.google.com> and **Add project** (Analytics
   optional — you can skip it).
2. **Build → Authentication → Get started → Sign-in method →** enable
   **Email/Password**.
3. **Authentication → Users → Add user** and create the examiner account:
   - **Email:** `examiner@kidsbooks.com`
   - **Password:** `Test123!`
   (Firebase does **not** verify that the email is real — any email-formatted
   string works because email verification is intentionally off.)
4. **Build → Firestore Database → Create database →** choose a location →
   start in **Test mode** (you'll lock it down in step 5).

### 2.2 Connect this app to the Firebase project
Run these from the project folder
(`...\FinalTask_ChildernBooksApp\children_books_app`):

```powershell
# Install the CLIs (one-time, if not already installed)
npm install -g firebase-tools
dart pub global activate flutterfire_cli

# Log in to Firebase (opens a browser — complete the Google login)
firebase login

# Wire this app to your Firebase project (select it, choose the Android platform)
flutterfire configure
```

`flutterfire configure` **overwrites** `lib/firebase_options.dart` with real
values and wires `android/app/google-services.json` + the Gradle plugins
automatically. (Until you run it, `lib/firebase_options.dart` is just a
placeholder and the app will not connect.)

### 2.3 First run (seeds the catalog automatically)
```powershell
flutter pub get
flutter run
```
On the first launch **after you log in**, the app automatically seeds the
`books` collection in Firestore with the 12 built-in books (idempotent — it only
runs if the collection is empty). No manual Console data entry is needed.

> If the book list shows a "Could not load books" message mentioning an index,
> click the link in the error (or run `firebase deploy --only firestore:indexes`)
> to create the composite index. The index is also defined in
> `firestore.indexes.json`.

### 2.4 Lock down security rules (before submission)
The repository contains `firestore.rules` requiring authentication. Apply it:
```powershell
firebase deploy --only firestore:rules
```
…or paste its contents into **Firestore → Rules** in the Console.

### 2.5 Replace the placeholder book files (optional but recommended)
`assets/books/` ships with 12 tiny **valid placeholder** PDF/Word files so the
app builds and the download/open flow works immediately. Replace each with your
real story file **keeping the exact same filename** (`book1.pdf` … `book6.docx`),
then `flutter clean && flutter run`.

---

## 3. Dummy examiner login (for the grader)

| Field    | Value                   |
|----------|-------------------------|
| Email    | `examiner@kidsbooks.com`|
| Password | `Test123!`              |

The examiner can also tap **Register** to create their own account.

---

## 4. How to use the app (with screenshots)

1. **Login screen** — enter the credentials above and tap **Login**.
   _[screenshot: login screen]_
2. **Home** — "Choose your child's age": tap a card. The **left** column is
   **Word**, the **right** column is **PDF**.
   _[screenshot: home / age selection]_
3. **Book list** — tap **GET** to start a (simulated) download; the progress
   ring animates and a **stop** button lets you cancel. When it finishes the
   button becomes **OPEN**; tap it to open the file.
   _[screenshot: book list mid-download]_
4. **Upload** — tap **Upload Book**, pick a `.pdf`/`.docx`, enter a title, and
   confirm. The new book appears in the list already showing **OPEN**.
   _[screenshot: upload dialog]_
5. **Logout** — tap the logout icon in the top-right of Home.

---

## 5. Input validation & error handling (quick sanity check)

- [ ] Logging in with empty fields shows inline messages (not a silent no-op).
- [ ] Invalid email format shows "Please enter a valid email".
- [ ] Password shorter than 6 chars shows a message.
- [ ] Wrong credentials show **"Email or password is incorrect"**
      (covers `user-not-found` / `wrong-password` / `invalid-credential`).
- [ ] Examiner can log in with the documented dummy credentials.
- [ ] Home shows all three age groups under both Word and PDF.
- [ ] A card opens the correct age+format list with the correct AppBar icon.
- [ ] GET animates a progress ring; the stop button cancels it; then it becomes
      OPEN and the file opens.
- [ ] Upload adds a pdf/docx with a title to the current list and it opens.
- [ ] Logout returns to the Login screen.

---

## 6. Project / source notes

- State management: plain `StatefulWidget` + `setState` with small service
  classes (`AuthService`, `BookRepository`, `DownloadService`).
- Git: feature branches (`feature/firebase-setup`, `feature/auth`,
  `feature/home-age-selection`, `feature/book-list-download`,
  `feature/upload-book`, `feature/polish-ui`) merged into `main`.
- `lib/firebase_options.dart` and `android/app/google-services.json` are
  client-side identifiers (not secrets) and are safe to commit; access is
  protected by the Firestore security rules. No service-account keys are used.

---

## 7. Submitters

| Name | Student ID | Phone (one team member) |
|------|------------|--------------------------|
|      |            |                          |
|      |            |                          |
