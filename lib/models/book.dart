import 'package:cloud_firestore/cloud_firestore.dart';

/// A single catalog entry. There is one [Book] document per file, so a story
/// that exists as both a PDF and a Word file is represented by two [Book]s.
class Book {
  /// Firestore document id.
  final String id;
  final String title;

  /// One of `"0-4"`, `"4-8"`, `"8-12"`.
  final String ageGroup;

  /// `"pdf"` or `"docx"`.
  final String format;

  /// Bundled asset filename for built-in books (e.g. `book1.pdf`), or the
  /// stored filename for uploaded books.
  final String assetName;

  /// Sort order within its (ageGroup, format) list.
  final int order;

  /// `"builtin"` (seeded) or `"upload"` (user-added).
  final String source;

  const Book({
    required this.id,
    required this.title,
    required this.ageGroup,
    required this.format,
    required this.assetName,
    required this.order,
    required this.source,
  });

  bool get isBuiltin => source == 'builtin';
  bool get isUpload => source == 'upload';

  factory Book.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Book(
      id: doc.id,
      title: (data['title'] as String?) ?? '',
      ageGroup: (data['ageGroup'] as String?) ?? '',
      format: (data['format'] as String?) ?? '',
      assetName: (data['assetName'] as String?) ?? '',
      order: (data['order'] as num?)?.toInt() ?? 0,
      source: (data['source'] as String?) ?? 'builtin',
    );
  }

  /// Map for writing to Firestore. [createdAt] is set with a server timestamp.
  Map<String, dynamic> toMap() => {
        'title': title,
        'ageGroup': ageGroup,
        'format': format,
        'assetName': assetName,
        'order': order,
        'source': source,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
