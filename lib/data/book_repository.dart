import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/book.dart';

/// Reads and appends to the `books` collection in Firestore.
class BookRepository {
  BookRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _books =>
      _db.collection('books');

  /// Live list of books for one age group + format, ordered by `order`.
  ///
  /// The two equality filters plus the order-by require a composite index
  /// (ageGroup, format, order). It is defined in `firestore.indexes.json`;
  /// if missing, Firestore throws and prints a one-click console link to
  /// create it.
  Stream<List<Book>> watchBooks({
    required String ageGroup,
    required String format,
  }) {
    return _books
        .where('ageGroup', isEqualTo: ageGroup)
        .where('format', isEqualTo: format)
        .orderBy('order')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Book.fromDoc).toList());
  }

  /// Appends a user-uploaded book and returns the new document id (used to
  /// build the canonical on-device file path — see [DownloadService]).
  Future<String> addUploadedBook({
    required String title,
    required String ageGroup,
    required String format,
    required String assetName,
    int order = 1000,
  }) async {
    final ref = await _books.add({
      'title': title,
      'ageGroup': ageGroup,
      'format': format,
      'assetName': assetName,
      'order': order,
      'source': 'upload',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }
}
