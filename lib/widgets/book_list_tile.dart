import 'dart:async';

import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';

import '../models/book.dart';
import '../services/download_service.dart';

enum _RowState { idle, downloading, downloaded }

/// A single book row that tracks its own download state:
/// GET -> (progress ring + stop) -> OPEN.
class BookListTile extends StatefulWidget {
  final Book book;
  final DownloadService downloadService;

  const BookListTile({
    super.key,
    required this.book,
    required this.downloadService,
  });

  @override
  State<BookListTile> createState() => _BookListTileState();
}

class _BookListTileState extends State<BookListTile> {
  _RowState _state = _RowState.idle;
  double _progress = 0;
  StreamSubscription<double>? _sub;

  @override
  void initState() {
    super.initState();
    _refreshDownloadedState();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _refreshDownloadedState() async {
    final exists = await widget.downloadService.isDownloaded(widget.book);
    if (!mounted) return;
    setState(() => _state = exists ? _RowState.downloaded : _RowState.idle);
  }

  void _startDownload() {
    setState(() {
      _state = _RowState.downloading;
      _progress = 0;
    });
    _sub = widget.downloadService.download(widget.book).listen(
      (p) {
        if (!mounted) return;
        setState(() => _progress = p);
      },
      onDone: () {
        _sub = null;
        if (!mounted) return;
        setState(() => _state = _RowState.downloaded);
      },
      onError: (Object _) {
        _sub = null;
        if (!mounted) return;
        setState(() => _state = _RowState.idle);
        _snack('Download failed. Please try again.');
      },
      cancelOnError: true,
    );
  }

  void _cancelDownload() {
    _sub?.cancel();
    _sub = null;
    if (!mounted) return;
    setState(() {
      _state = _RowState.idle;
      _progress = 0;
    });
  }

  Future<void> _open() async {
    final result = await widget.downloadService.open(widget.book);
    if (!mounted) return;
    if (result.type != ResultType.done) {
      _snack(_openMessage(result.type));
    }
  }

  String _openMessage(ResultType type) {
    switch (type) {
      case ResultType.noAppToOpen:
        return 'No app found to open this '
            '${widget.book.format.toUpperCase()} file.';
      case ResultType.fileNotFound:
        return 'File not found. Try downloading it again.';
      case ResultType.permissionDenied:
        return 'Permission denied while opening the file.';
      default:
        return 'Could not open the file.';
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Color _leadingColor() {
    const palette = [
      Color(0xFF6A4FB6),
      Color(0xFF2E7D32),
      Color(0xFFEF6C00),
      Color(0xFF00838F),
      Color(0xFFC2185B),
      Color(0xFF455A64),
    ];
    return palette[widget.book.title.hashCode.abs() % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: _leadingColor(),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.menu_book, color: Colors.white),
      ),
      title: Text(widget.book.title),
      subtitle: widget.book.isUpload ? const Text('Uploaded') : null,
      trailing: _buildTrailing(),
    );
  }

  Widget _buildTrailing() {
    switch (_state) {
      case _RowState.idle:
        return TextButton(
          onPressed: _startDownload,
          child: const Text('GET'),
        );
      case _RowState.downloading:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                value: _progress,
                strokeWidth: 3,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.stop, size: 20),
              tooltip: 'Cancel download',
              onPressed: _cancelDownload,
            ),
          ],
        );
      case _RowState.downloaded:
        return TextButton(
          onPressed: _open,
          child: const Text('OPEN'),
        );
    }
  }
}
