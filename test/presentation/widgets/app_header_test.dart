import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_slicer/core/constants/app_constants.dart';
import 'package:pdf_slicer/presentation/widgets/app_header.dart';

void main() {
  group('AppHeader', () {
    testWidgets('displays the app title', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: AppHeader())),
      );

      expect(find.text(AppConstants.appTitle), findsOneWidget);
    });

    testWidgets('displays the subtitle', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: AppHeader())),
      );

      expect(find.text(AppConstants.appSubtitle), findsOneWidget);
    });

    testWidgets('shows the document icon', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: AppHeader())),
      );

      expect(find.byIcon(Icons.description_outlined), findsOneWidget);
    });
  });
}
