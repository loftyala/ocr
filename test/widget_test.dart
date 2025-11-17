// This is a basic Flutter widget test for the OCR app.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ocr/main.dart';

void main() {
  testWidgets('OCR app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const OcrApp());

    // Verify that the app loads with the image page
    expect(find.text('OCR Form Extractor'), findsOneWidget);
    expect(find.text('Capture or Upload Image'), findsOneWidget);
    expect(find.byIcon(Icons.camera_alt), findsOneWidget);
    expect(find.byIcon(Icons.photo_library), findsOneWidget);
  });
}
