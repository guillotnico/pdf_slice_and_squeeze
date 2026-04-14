import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_slicer/presentation/widgets/drop_zone.dart';

void main() {
  group('DropZone', () {
    testWidgets('shows idle state with upload prompt', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DropZone(isLoading: false, onTap: () {}),
          ),
        ),
      );

      expect(find.text('Drop your PDF here'), findsOneWidget);
      expect(find.text('or click to browse'), findsOneWidget);
      expect(find.byIcon(Icons.upload_file_outlined), findsOneWidget);
    });

    testWidgets('shows loading spinner when isLoading is true', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DropZone(isLoading: true, onTap: () {}),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading pages...'), findsOneWidget);
      expect(find.text('Drop your PDF here'), findsNothing);
    });

    testWidgets('calls onTap when tapped in idle state', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DropZone(isLoading: false, onTap: () => tapped = true),
          ),
        ),
      );

      await tester.tap(find.text('Drop your PDF here'));
      expect(tapped, isTrue);
    });

    testWidgets('does not call onTap when loading', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DropZone(isLoading: true, onTap: () => tapped = true),
          ),
        ),
      );

      await tester.tap(find.byType(DropZone));
      expect(tapped, isFalse);
    });
  });
}
