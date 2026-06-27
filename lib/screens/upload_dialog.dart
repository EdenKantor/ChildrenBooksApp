import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../data/book_repository.dart';
import '../services/download_service.dart';

/// Result of the upload dialog. `null` means the user cancelled.
typedef UploadOutcome = ({bool ok, String message});

/// Shows the upload dialog pre-filled with the current [ageGroup]/[format].
Future<UploadOutcome?> showUploadBookDialog(
  BuildContext context, {
  required String ageGroup,
  required String format,
  required BookRepository repository,
  required DownloadService downloadService,
}) {
  return showDialog<UploadOutcome>(
    context: context,
    builder: (_) => _UploadDialog(
      ageGroup: ageGroup,
      format: format,
      repository: repository,
      downloadService: downloadService,
    ),
  );
}

class _UploadDialog extends StatefulWidget {
  final String ageGroup;
  final String format;
  final BookRepository repository;
  final DownloadService downloadService;

  const _UploadDialog({
    required this.ageGroup,
    required this.format,
    required this.repository,
    required this.downloadService,
  });

  @override
  State<_UploadDialog> createState() => _UploadDialogState();
}

class _UploadDialogState extends State<_UploadDialog> {
  final _title = TextEditingController();
  PlatformFile? _picked;
  bool _busy = false;
  String? _titleError;
  bool _showFileHint = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    // Restrict to the active list's format so the picked file always matches
    // the column the user is uploading into (and therefore appears in it).
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: [widget.format],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    setState(() {
      _picked = result.files.single;
      _showFileHint = false;
    });
  }

  String _sanitize(String name) {
    final cleaned = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    return cleaned.isEmpty ? 'file' : cleaned;
  }

  Future<void> _confirm() async {
    final title = _title.text.trim();
    final picked = _picked;
    setState(() {
      _titleError = title.isEmpty ? 'Please enter a title' : null;
      _showFileHint = picked == null;
    });
    if (title.isEmpty || picked == null) return;

    setState(() => _busy = true);
    try {
      final assetName = _sanitize(picked.name);
      final id = await widget.repository.addUploadedBook(
        title: title,
        ageGroup: widget.ageGroup,
        format: widget.format,
        assetName: assetName,
      );

      final path = picked.path;
      if (path != null) {
        await widget.downloadService.importUploadedFile(
          bookId: id,
          assetName: assetName,
          source: File(path),
        );
      } else if (picked.bytes != null) {
        await widget.downloadService.importUploadedBytes(
          bookId: id,
          assetName: assetName,
          bytes: picked.bytes!,
        );
      } else {
        throw StateError('Picked file has neither a path nor bytes.');
      }

      if (!mounted) return;
      Navigator.of(context).pop((ok: true, message: 'Uploaded "$title"'));
    } catch (_) {
      if (!mounted) return;
      Navigator.of(context)
          .pop((ok: false, message: 'Upload failed. Please try again.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final fileName = _picked?.name;
    return AlertDialog(
      title: const Text('Upload Book'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ages ${widget.ageGroup} · ${widget.format.toUpperCase()}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy ? null : _pickFile,
              icon: const Icon(Icons.attach_file),
              label: Text(
                fileName == null
                    ? 'Pick a .${widget.format} file'
                    : 'Change file',
              ),
            ),
            if (fileName != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  fileName,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            if (_showFileHint)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Please pick a .${widget.format} file.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              enabled: !_busy,
              decoration: InputDecoration(
                labelText: 'Title',
                border: const OutlineInputBorder(),
                errorText: _titleError,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _busy ? null : _confirm,
          child: _busy
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Upload'),
        ),
      ],
    );
  }
}
