These 12 files (book1.pdf … book6.docx) are PLACEHOLDERS.

They are tiny but valid PDF / Word files so the app builds and the
download/open flow works out of the box. Replace each one with your real
generated story file of the same name (keep the exact filenames), then run:

    flutter clean && flutter run

The filenames are referenced by the Firestore catalog (the `assetName`
field seeded in lib/data/seed.dart), so do not rename them.
