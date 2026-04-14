import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_slicer/presentation/widgets/export_bar.dart';

void main() {
  group('ExportBar', () {
    testWidgets('displays selection count (singular)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExportBar(
              sortedSelection: const [3],
              isExporting: false,
              exportProgress: '',
              onExport: () {},
            ),
          ),
        ),
      );

      expect(find.textContaining('1 page selected'), findsOneWidget);
      expect(find.textContaining('p.3'), findsOneWidget);
    });

    testWidgets('displays selection count (plural)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExportBar(
              sortedSelection: const [1, 3, 5],
              isExporting: false,
              exportProgress: '',
              onExport: () {},
            ),
          ),
        ),
      );

      expect(find.textContaining('3 pages selected'), findsOneWidget);
      expect(find.textContaining('p.1, 3, 5'), findsOneWidget);
    });

    testWidgets('shows export button in idle state', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExportBar(
              sortedSelection: const [1],
              isExporting: false,
              exportProgress: '',
              onExport: () {},
            ),
          ),
        ),
      );

      expect(find.text('Export PDF'), findsOneWidget);
      expect(find.byIcon(Icons.download_rounded), findsOneWidget);
    });

    testWidgets('shows spinner and label when exporting', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExportBar(
              sortedSelection: const [1, 2],
              isExporting: true,
              exportProgress: 'Building PDF...',
              onExport: () {},
            ),
          ),
        ),
      );

      expect(find.text('Exporting...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Building PDF...'), findsOneWidget);
      expect(find.text('Export PDF'), findsNothing);
    });

    testWidgets('calls onExport when button is tapped', (tester) async {
      var exported = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExportBar(
              sortedSelection: const [2, 4],
              isExporting: false,
              exportProgress: '',
              onExport: () => exported = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Export PDF'));
      expect(exported, isTrue);
    });

    testWidgets('does not call onExport when already exporting', (tester) async {
      var callCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExportBar(
              sortedSelection: const [1],
              isExporting: true,
              exportProgress: 'Working...',
              onExport: () => callCount++,
            ),
          ),
        ),
      );

      // Tap the exporting button area.
      await tester.tap(find.text('Exporting...'));
      expect(callCount, 0);
    });

    testWidgets('hides progress text when empty', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExportBar(
              sortedSelection: const [1],
              isExporting: false,
              exportProgress: '',
              onExport: () {},
            ),
          ),
        ),
      );

      // No progress text should appear.
      expect(find.textContaining('Building'), findsNothing);
      expect(find.textContaining('Extracting'), findsNothing);
    });
  });
}
