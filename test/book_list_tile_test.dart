// Widget tests for the book row's download control: the stop square must sit
// centered inside the progress ring, and tapping the control must cancel the
// download. Uses a fake DownloadService so no Firebase/plugins are needed.

import 'dart:async';

import 'package:children_books_app/models/book.dart';
import 'package:children_books_app/services/download_service.dart';
import 'package:children_books_app/widgets/book_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDownloadService extends DownloadService {
  _FakeDownloadService(this.controller);
  final StreamController<double> controller;
  bool isDownloadedResult = false;

  @override
  Future<bool> isDownloaded(Book book) async => isDownloadedResult;

  @override
  Stream<double> download(Book book) => controller.stream;
}

const _book = Book(
  id: 't1',
  title: 'Test Book',
  ageGroup: '0-4',
  format: 'pdf',
  assetName: 'book1.pdf',
  order: 1,
  source: 'builtin',
);

void main() {
  testWidgets('downloading: stop square centered in ring, tap cancels',
      (tester) async {
    var cancelled = false;
    final controller = StreamController<double>.broadcast(onCancel: () {
      cancelled = true;
    });
    addTearDown(controller.close);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BookListTile(
          book: _book,
          downloadService: _FakeDownloadService(controller),
        ),
      ),
    ));
    await tester.pump(); // isDownloaded() resolves -> GET

    expect(find.text('GET'), findsOneWidget);

    // Start the (fake) download and push some progress.
    await tester.tap(find.text('GET'));
    await tester.pump();
    controller.add(0.4);
    await tester.pump();

    // Ring + stop square both present.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byIcon(Icons.stop), findsOneWidget);

    // The square shares the ring's center (square centered inside the ring).
    final ringCenter = tester.getCenter(find.byType(CircularProgressIndicator));
    final stopCenter = tester.getCenter(find.byIcon(Icons.stop));
    expect((ringCenter - stopCenter).distance, lessThan(1.0));

    // The whole control is tappable and cancels the download.
    await tester.tap(find.byIcon(Icons.stop));
    await tester.pump(); // cancel()
    await tester.pump(); // onCancel + setState
    expect(cancelled, isTrue);
    expect(find.text('GET'), findsOneWidget); // back to idle
  });

  testWidgets('already-downloaded book shows OPEN', (tester) async {
    final controller = StreamController<double>.broadcast();
    addTearDown(controller.close);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BookListTile(
          book: _book,
          downloadService: _FakeDownloadService(controller)
            ..isDownloadedResult = true,
        ),
      ),
    ));
    await tester.pump();

    expect(find.text('OPEN'), findsOneWidget);
  });
}
