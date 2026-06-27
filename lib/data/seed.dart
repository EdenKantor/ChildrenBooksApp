import 'package:cloud_firestore/cloud_firestore.dart';

/// The 12 built-in catalog entries: 6 stories x (pdf + docx).
const List<Map<String, dynamic>> _seedBooks = [
  {'title': 'Book 1', 'ageGroup': '0-4', 'format': 'pdf', 'assetName': 'book1.pdf', 'order': 1},
  {'title': 'Book 1', 'ageGroup': '0-4', 'format': 'docx', 'assetName': 'book1.docx', 'order': 1},
  {'title': 'Book 2', 'ageGroup': '0-4', 'format': 'pdf', 'assetName': 'book2.pdf', 'order': 2},
  {'title': 'Book 2', 'ageGroup': '0-4', 'format': 'docx', 'assetName': 'book2.docx', 'order': 2},
  {'title': 'Book 3', 'ageGroup': '4-8', 'format': 'pdf', 'assetName': 'book3.pdf', 'order': 1},
  {'title': 'Book 3', 'ageGroup': '4-8', 'format': 'docx', 'assetName': 'book3.docx', 'order': 1},
  {'title': 'Book 4', 'ageGroup': '4-8', 'format': 'pdf', 'assetName': 'book4.pdf', 'order': 2},
  {'title': 'Book 4', 'ageGroup': '4-8', 'format': 'docx', 'assetName': 'book4.docx', 'order': 2},
  {'title': 'Book 5', 'ageGroup': '8-12', 'format': 'pdf', 'assetName': 'book5.pdf', 'order': 1},
  {'title': 'Book 5', 'ageGroup': '8-12', 'format': 'docx', 'assetName': 'book5.docx', 'order': 1},
  {'title': 'Book 6', 'ageGroup': '8-12', 'format': 'pdf', 'assetName': 'book6.pdf', 'order': 2},
  {'title': 'Book 6', 'ageGroup': '8-12', 'format': 'docx', 'assetName': 'book6.docx', 'order': 2},
];

/// Runs at most once per app session.
bool _seedAttempted = false;

/// Populates the `books` collection with the 12 built-in entries if (and only
/// if) it is currently empty. Idempotent and safe to call repeatedly.
///
/// Call this only when a user is signed in — the production security rules
/// require authentication to read or write `books`.
Future<void> seedBooksIfEmpty() async {
  if (_seedAttempted) return;

  final books = FirebaseFirestore.instance.collection('books');
  try {
    final existing = await books.limit(1).get();
    if (existing.docs.isEmpty) {
      final batch = FirebaseFirestore.instance.batch();
      for (final entry in _seedBooks) {
        batch.set(books.doc(), {
          ...entry,
          'source': 'builtin',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    }
    // Mark as done only after a fully successful attempt, so a transient
    // failure (offline first launch, cold start) can still retry later.
    _seedAttempted = true;
  } catch (_) {
    rethrow; // leave _seedAttempted false for a later retry
  }
}
