import 'package:flutter/material.dart';

/// Shared visual language for the two file formats so the Home cards, the
/// list AppBar, and the rows all stay consistent.

IconData formatIcon(String format) =>
    format == 'pdf' ? Icons.picture_as_pdf : Icons.description;

Color formatColor(String format) =>
    format == 'pdf' ? const Color(0xFFD32F2F) : const Color(0xFF1565C0);

/// Human label: Word for docx, PDF for pdf.
String formatLabel(String format) => format == 'pdf' ? 'PDF' : 'Word';
