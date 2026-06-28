import 'package:flutter/material.dart';

import '../data/book_repository.dart';
import '../models/book.dart';
import '../services/download_service.dart';
import '../utils/format_visuals.dart';
import '../widgets/book_list_tile.dart';
import 'upload_dialog.dart';

/// Lists the books for one ([ageGroup], [format]) pair via a live Firestore
/// stream.
///
/// Each row offers a simulated download (GET -> animated progress with a stop
/// button -> OPEN) backed by [DownloadService], and the screen has an
/// "Upload Book" action pre-filled with this list's age group and format. The
/// stream is created once in [State] (see `_booksStream`) so it is not rebuilt
/// on every `build`.
class BookListScreen extends StatefulWidget {
  final String ageGroup;
  final String format;

  const BookListScreen({
    super.key,
    required this.ageGroup,
    required this.format,
  });

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  final _repo = BookRepository();
  final _downloads = DownloadService();

  // Created once: ageGroup/format are fixed for this screen's lifetime, so the
  // Firestore stream must not be rebuilt on every build() (that would reset the
  // StreamBuilder to a loading flash and churn the snapshot listener).
  late final Stream<List<Book>> _booksStream = _repo.watchBooks(
    ageGroup: widget.ageGroup,
    format: widget.format,
  );

  Future<void> _upload() async {
    final outcome = await showUploadBookDialog(
      context,
      ageGroup: widget.ageGroup,
      format: widget.format,
      repository: _repo,
      downloadService: _downloads,
    );
    if (!mounted || outcome == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(outcome.message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ages ${widget.ageGroup}'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Tooltip(
              message: formatLabel(widget.format),
              child: Icon(formatIcon(widget.format)),
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<Book>>(
        stream: _booksStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _MessageView(
              icon: Icons.error_outline,
              title: 'Could not load books',
              detail: '${snapshot.error}',
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final books = snapshot.data ?? const <Book>[];
          if (books.isEmpty) {
            return const _MessageView(
              icon: Icons.menu_book_outlined,
              title: 'No books yet',
              detail: 'Tap "Upload Book" below to add one.',
            );
          }
          return ListView.separated(
            itemCount: books.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, i) => BookListTile(
              key: ValueKey(books[i].id),
              book: books[i],
              downloadService: _downloads,
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _upload,
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload Book'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;

  const _MessageView({
    required this.icon,
    required this.title,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              detail,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
