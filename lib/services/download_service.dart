import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../models/book.dart';

/// Handles the *simulated* download, local-file resolution, and opening of
/// books. No Firebase Storage is used — built-in books are bundled assets that
/// get copied into the app documents directory; uploaded books are copied
/// there at upload time.
class DownloadService {
  /// `{appDocs}/books`, created on first use.
  Future<Directory> _booksDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/books');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Canonical on-device path for a book: `{appDocs}/books/{id}_{assetName}`.
  /// Both built-in and uploaded books resolve the same way.
  Future<String> localPath(Book book) async {
    final dir = await _booksDir();
    return '${dir.path}/${book.id}_${book.assetName}';
  }

  /// True when the book's file already exists locally (so the row shows OPEN).
  Future<bool> isDownloaded(Book book) async {
    return File(await localPath(book)).exists();
  }

  /// Copies a user-picked file into local storage under [bookId]'s canonical
  /// name. Used by the upload flow so the new book is immediately "downloaded".
  Future<void> importUploadedFile({
    required String bookId,
    required String assetName,
    required File source,
  }) async {
    final dir = await _booksDir();
    await source.copy('${dir.path}/${bookId}_$assetName');
  }

  /// Bytes variant of [importUploadedFile] for pickers that return in-memory
  /// data instead of a file path.
  Future<void> importUploadedBytes({
    required String bookId,
    required String assetName,
    required List<int> bytes,
  }) async {
    final dir = await _booksDir();
    await File('${dir.path}/${bookId}_$assetName')
        .writeAsBytes(bytes, flush: true);
  }

  /// Simulated download. Emits progress `0.0 -> 1.0` over ~1.8s, then commits
  /// the file.
  ///
  /// Cancellation safety: bytes are written to a `.part` temp file and only
  /// renamed onto the canonical path as the very last step, so a cancel during
  /// the progress loop leaves nothing behind, and a cancel during the brief
  /// write window can only leave a stray `.part` (never the canonical path that
  /// [isDownloaded] checks) — and the `finally` deletes it.
  Stream<double> download(Book book) async* {
    final file = File(await localPath(book));

    // Uploaded books are never bundled assets — their bytes live only on this
    // device. If present, there is nothing to materialize; if gone, they cannot
    // be re-fetched from a bundle.
    if (book.isUpload) {
      if (await file.exists()) {
        yield 1.0;
        return;
      }
      throw StateError('This uploaded file is no longer available on this device.');
    }

    final tmp = File('${file.path}.part');
    var completed = false;
    try {
      // Load the asset up front so the only post-loop work is the commit.
      final data = await rootBundle.load('assets/books/${book.assetName}');
      final bytes =
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);

      const steps = 20;
      for (var i = 1; i <= steps; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 90));
        yield i / steps; // a cancel during the loop is observed here
      }

      await tmp.writeAsBytes(bytes, flush: true);
      await tmp.rename(file.path); // atomic commit to the canonical path
      completed = true;
      yield 1.0;
    } finally {
      // Cancelled/failed before finishing -> remove any partial leftovers.
      if (!completed) {
        for (final f in [tmp, file]) {
          if (await f.exists()) {
            try {
              await f.delete();
            } catch (_) {
              // best-effort cleanup
            }
          }
        }
      }
    }
  }

  /// Opens the local copy in the device's default viewer. Returns the
  /// [OpenResult] so the caller can surface a message when it is not `done`
  /// (e.g. no installed app can open `.docx`).
  Future<OpenResult> open(Book book) async {
    return OpenFilex.open(await localPath(book));
  }
}
