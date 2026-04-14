import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_slicer/core/theme/app_theme.dart';
import 'package:pdf_slicer/presentation/pages/home_page.dart';
import 'package:pdf_slicer/presentation/widgets/drop_zone.dart';
import 'package:pdf_slicer/presentation/widgets/export_bar.dart';
import 'package:pdf_slicer/presentation/widgets/page_card.dart';
import 'package:pdf_slicer/presentation/widgets/toolbar.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakePdfRepository repo;

  setUp(() {
    repo = FakePdfRepository();
  });

  Widget buildApp() {
    return MaterialApp(
      theme: AppTheme.dark(),
      home: HomePage(repository: repo),
    );
  }

  // -------------------------------------------------------------------------
  // Initial screen
  // -------------------------------------------------------------------------

  group('initial screen', () {
    testWidgets('shows DropZone when no document is loaded', (tester) async {
      await tester.pumpWidget(buildApp());

      expect(find.byType(DropZone), findsOneWidget);
      expect(find.text('Drop your PDF here'), findsOneWidget);
      expect(find.byType(Toolbar), findsNothing);
      expect(find.byType(PageCard), findsNothing);
    });

    testWidgets('shows app header', (tester) async {
      await tester.pumpWidget(buildApp());

      expect(find.text('PDF Slicer'), findsOneWidget);
      expect(find.text('Extract & combine pages'), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  // Loading a document
  // -------------------------------------------------------------------------

  group('loading a document', () {
    testWidgets('shows workspace after file is picked and loaded',
        (tester) async {
      // Configure fake to auto-pick a file.
      repo.pickFileBytes = fakePdfBytes;
      repo.pickFileName = 'invoice.pdf';
      repo.loadDocumentResult = createTestDocument(
        pageCount: 4,
        fileName: 'invoice.pdf',
      );

      await tester.pumpWidget(buildApp());

      // Tap the drop zone to trigger pickAndLoad.
      await tester.tap(find.byType(DropZone));
      await tester.pumpAndSettle();

      // Drop zone should be replaced by workspace.
      expect(find.byType(DropZone), findsNothing);
      expect(find.byType(Toolbar), findsOneWidget);
      expect(find.text('invoice.pdf'), findsOneWidget);
      expect(find.text('4 pages'), findsOneWidget);
      expect(find.byType(PageCard), findsNWidgets(4));
    });

    testWidgets('shows error banner when loading fails', (tester) async {
      repo.pickFileBytes = fakePdfBytes;
      repo.pickFileName = 'broken.pdf';
      repo.loadDocumentError = Exception('invalid format');

      await tester.pumpWidget(buildApp());
      await tester.tap(find.byType(DropZone));
      await tester.pumpAndSettle();

      expect(find.textContaining('invalid format'), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  // Page selection flow
  // -------------------------------------------------------------------------

  group('page selection', () {
    setUp(() {
      repo.pickFileBytes = fakePdfBytes;
      repo.pickFileName = 'doc.pdf';
      repo.loadDocumentResult = createTestDocument(
        pageCount: 3,
        fileName: 'doc.pdf',
      );
    });

    Future<void> loadDocument(WidgetTester tester) async {
      await tester.pumpWidget(buildApp());
      await tester.tap(find.byType(DropZone));
      await tester.pumpAndSettle();
    }

    testWidgets('tapping a card selects it and shows export bar',
        (tester) async {
      await loadDocument(tester);

      // No export bar initially.
      expect(find.byType(ExportBar), findsNothing);

      // Tap the first page card.
      await tester.tap(find.byType(PageCard).first);
      await tester.pumpAndSettle();

      // Export bar should appear.
      expect(find.byType(ExportBar), findsOneWidget);
      expect(find.textContaining('1 page selected'), findsOneWidget);
    });

    testWidgets('tapping a selected card deselects it', (tester) async {
      await loadDocument(tester);

      // Select then deselect.
      await tester.tap(find.byType(PageCard).first);
      await tester.pumpAndSettle();
      expect(find.byType(ExportBar), findsOneWidget);

      await tester.tap(find.byType(PageCard).first);
      await tester.pumpAndSettle();
      expect(find.byType(ExportBar), findsNothing);
    });

    testWidgets('selecting multiple pages updates the count', (tester) async {
      await loadDocument(tester);

      final cards = find.byType(PageCard);
      await tester.tap(cards.at(0));
      await tester.pumpAndSettle();
      await tester.tap(cards.at(2));
      await tester.pumpAndSettle();

      expect(find.textContaining('2 pages selected'), findsOneWidget);
    });

    testWidgets('"Select all" selects every page', (tester) async {
      await loadDocument(tester);

      await tester.tap(find.text('Select all'));
      await tester.pumpAndSettle();

      expect(find.textContaining('3 pages selected'), findsOneWidget);
      expect(find.text('Deselect all'), findsOneWidget);
    });

    testWidgets('"Deselect all" clears selection', (tester) async {
      await loadDocument(tester);

      await tester.tap(find.text('Select all'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Deselect all'));
      await tester.pumpAndSettle();

      expect(find.byType(ExportBar), findsNothing);
      expect(find.text('Select all'), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  // Export flow
  // -------------------------------------------------------------------------

  group('export', () {
    setUp(() {
      repo.pickFileBytes = fakePdfBytes;
      repo.pickFileName = 'doc.pdf';
      repo.loadDocumentResult = createTestDocument(
        pageCount: 3,
        fileName: 'doc.pdf',
      );
    });

    Future<void> loadAndSelect(WidgetTester tester) async {
      await tester.pumpWidget(buildApp());
      await tester.tap(find.byType(DropZone));
      await tester.pumpAndSettle();
      // Select pages 1 and 3.
      final cards = find.byType(PageCard);
      await tester.tap(cards.at(0));
      await tester.pumpAndSettle();
      await tester.tap(cards.at(2));
      await tester.pumpAndSettle();
    }

    testWidgets('export button triggers repository export', (tester) async {
      await loadAndSelect(tester);

      await tester.tap(find.text('Export PDF'));
      await tester.pumpAndSettle();

      expect(repo.exportPagesCallCount, 1);
      expect(repo.lastExportedPages, [1, 3]);
    });

    testWidgets('shows error when export fails', (tester) async {
      repo.exportPagesError = Exception('write error');

      await loadAndSelect(tester);

      await tester.tap(find.text('Export PDF'));
      await tester.pumpAndSettle();

      expect(find.textContaining('write error'), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  // Reset flow
  // -------------------------------------------------------------------------

  group('reset', () {
    testWidgets('"New PDF" returns to drop zone', (tester) async {
      repo.pickFileBytes = fakePdfBytes;
      repo.pickFileName = 'doc.pdf';
      repo.loadDocumentResult = createTestDocument(fileName: 'doc.pdf');

      await tester.pumpWidget(buildApp());
      await tester.tap(find.byType(DropZone));
      await tester.pumpAndSettle();

      // Workspace is visible.
      expect(find.byType(Toolbar), findsOneWidget);

      // Tap "New PDF".
      await tester.tap(find.text('New PDF'));
      await tester.pumpAndSettle();

      // Back to drop zone.
      expect(find.byType(DropZone), findsOneWidget);
      expect(find.byType(Toolbar), findsNothing);
    });
  });

  // -------------------------------------------------------------------------
  // Error dismissal
  // -------------------------------------------------------------------------

  group('error dismissal', () {
    testWidgets('tapping close icon hides the error banner', (tester) async {
      repo.pickFileBytes = fakePdfBytes;
      repo.pickFileName = 'bad.pdf';
      repo.loadDocumentError = Exception('corrupt');

      await tester.pumpWidget(buildApp());
      await tester.tap(find.byType(DropZone));
      await tester.pumpAndSettle();

      expect(find.textContaining('corrupt'), findsOneWidget);

      // Dismiss the error.
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.textContaining('corrupt'), findsNothing);
    });
  });
}
