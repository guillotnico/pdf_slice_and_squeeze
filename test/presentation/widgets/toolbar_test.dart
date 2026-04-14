import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_slicer/presentation/widgets/toolbar.dart';

void main() {
  group('Toolbar', () {
    testWidgets('displays file name and page count', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Toolbar(
              fileName: 'report.pdf',
              pageCount: 12,
              allSelected: false,
              onToggleSelectAll: () {},
              onReset: () {},
            ),
          ),
        ),
      );

      expect(find.text('report.pdf'), findsOneWidget);
      expect(find.text('12 pages'), findsOneWidget);
    });

    testWidgets('shows "Select all" when not all selected', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Toolbar(
              fileName: 'f.pdf',
              pageCount: 5,
              allSelected: false,
              onToggleSelectAll: () {},
              onReset: () {},
            ),
          ),
        ),
      );

      expect(find.text('Select all'), findsOneWidget);
      expect(find.text('Deselect all'), findsNothing);
    });

    testWidgets('shows "Deselect all" when all selected', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Toolbar(
              fileName: 'f.pdf',
              pageCount: 5,
              allSelected: true,
              onToggleSelectAll: () {},
              onReset: () {},
            ),
          ),
        ),
      );

      expect(find.text('Deselect all'), findsOneWidget);
      expect(find.text('Select all'), findsNothing);
    });

    testWidgets('calls onToggleSelectAll when button is tapped', (tester) async {
      var called = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Toolbar(
              fileName: 'f.pdf',
              pageCount: 5,
              allSelected: false,
              onToggleSelectAll: () => called = true,
              onReset: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.text('Select all'));
      expect(called, isTrue);
    });

    testWidgets('calls onReset when "New PDF" is tapped', (tester) async {
      var reset = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Toolbar(
              fileName: 'f.pdf',
              pageCount: 5,
              allSelected: false,
              onToggleSelectAll: () {},
              onReset: () => reset = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('New PDF'));
      expect(reset, isTrue);
    });
  });
}
