import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_slicer/presentation/state/pdf_slicer_state.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakePdfRepository repo;
  late PdfSlicerState state;
  late int notifyCount;

  setUp(() {
    repo = FakePdfRepository();
    state = PdfSlicerState(repository: repo);
    notifyCount = 0;
    state.addListener(() => notifyCount++);
  });

  tearDown(() {
    state.dispose();
  });

  // -------------------------------------------------------------------------
  // Initial state
  // -------------------------------------------------------------------------

  group('initial state', () {
    test('has no document loaded', () {
      expect(state.document, isNull);
      expect(state.hasDocument, isFalse);
    });

    test('has empty selection', () {
      expect(state.selectedPages, isEmpty);
      expect(state.hasSelection, isFalse);
      expect(state.sortedSelection, isEmpty);
    });

    test('is not loading or exporting', () {
      expect(state.isLoading, isFalse);
      expect(state.isExporting, isFalse);
      expect(state.exportProgress, isEmpty);
    });

    test('has no error', () {
      expect(state.error, isNull);
    });

    test('pageCount is zero', () {
      expect(state.pageCount, 0);
    });

    test('allSelected is false when no document', () {
      expect(state.allSelected, isFalse);
    });
  });

  // -------------------------------------------------------------------------
  // loadDocument
  // -------------------------------------------------------------------------

  group('loadDocument', () {
    test('sets document on success', () async {
      final doc = createTestDocument(pageCount: 4, fileName: 'a.pdf');
      repo.loadDocumentResult = doc;

      await state.loadDocument(fakePdfBytes, 'a.pdf');

      expect(state.hasDocument, isTrue);
      expect(state.document!.pageCount, 4);
      expect(state.document!.fileName, 'a.pdf');
      expect(state.isLoading, isFalse);
      expect(state.error, isNull);
    });

    test('clears previous selection when loading new document', () async {
      // Load first document and select pages.
      await state.loadDocument(fakePdfBytes, 'first.pdf');
      state.togglePage(1);
      state.togglePage(2);
      expect(state.selectedPages, {1, 2});

      // Load second document.
      await state.loadDocument(fakePdfBytes, 'second.pdf');
      expect(state.selectedPages, isEmpty);
    });

    test('sets error on failure', () async {
      repo.loadDocumentError = Exception('corrupt file');

      await state.loadDocument(fakePdfBytes, 'bad.pdf');

      expect(state.hasDocument, isFalse);
      expect(state.error, contains('corrupt file'));
      expect(state.isLoading, isFalse);
    });

    test('notifies listeners during loading lifecycle', () async {
      await state.loadDocument(fakePdfBytes, 'test.pdf');

      // At least 2 notifications: start loading + finish loading.
      expect(notifyCount, greaterThanOrEqualTo(2));
    });

    test('delegates to repository with correct arguments', () async {
      await state.loadDocument(fakePdfBytes, 'doc.pdf');

      expect(repo.loadDocumentCallCount, 1);
      expect(repo.lastLoadedFileName, 'doc.pdf');
    });
  });

  // -------------------------------------------------------------------------
  // Page selection
  // -------------------------------------------------------------------------

  group('togglePage', () {
    setUp(() async {
      await state.loadDocument(fakePdfBytes, 'test.pdf');
      notifyCount = 0;
    });

    test('selects an unselected page', () {
      state.togglePage(2);
      expect(state.selectedPages, {2});
      expect(state.hasSelection, isTrue);
    });

    test('deselects an already selected page', () {
      state.togglePage(2);
      state.togglePage(2);
      expect(state.selectedPages, isEmpty);
      expect(state.hasSelection, isFalse);
    });

    test('supports selecting multiple pages', () {
      state.togglePage(1);
      state.togglePage(3);
      expect(state.selectedPages, {1, 3});
    });

    test('notifies listeners on each toggle', () {
      state.togglePage(1);
      state.togglePage(2);
      expect(notifyCount, 2);
    });
  });

  group('sortedSelection', () {
    setUp(() async {
      await state.loadDocument(fakePdfBytes, 'test.pdf');
    });

    test('returns pages in ascending order regardless of selection order', () {
      state.togglePage(3);
      state.togglePage(1);
      state.togglePage(2);
      expect(state.sortedSelection, [1, 2, 3]);
    });

    test('returns empty list when nothing is selected', () {
      expect(state.sortedSelection, isEmpty);
    });
  });

  group('toggleSelectAll', () {
    setUp(() async {
      await state.loadDocument(fakePdfBytes, 'test.pdf');
      notifyCount = 0;
    });

    test('selects all pages when none are selected', () {
      state.toggleSelectAll();
      expect(state.selectedPages.length, state.pageCount);
      expect(state.allSelected, isTrue);
    });

    test('deselects all pages when all are already selected', () {
      state.toggleSelectAll(); // select all
      state.toggleSelectAll(); // deselect all
      expect(state.selectedPages, isEmpty);
      expect(state.allSelected, isFalse);
    });

    test('selects all pages when only some are selected', () {
      state.togglePage(1);
      state.toggleSelectAll();
      expect(state.selectedPages.length, state.pageCount);
      expect(state.allSelected, isTrue);
    });

    test('notifies listeners', () {
      state.toggleSelectAll();
      expect(notifyCount, 1);
    });
  });

  // -------------------------------------------------------------------------
  // Export
  // -------------------------------------------------------------------------

  group('exportSelectedPages', () {
    setUp(() async {
      await state.loadDocument(fakePdfBytes, 'test.pdf');
      state.togglePage(1);
      state.togglePage(3);
      notifyCount = 0;
    });

    test('does nothing when no pages are selected', () async {
      // Deselect everything first.
      state.togglePage(1);
      state.togglePage(3);
      notifyCount = 0;

      await state.exportSelectedPages();

      expect(repo.exportPagesCallCount, 0);
      expect(notifyCount, 0);
    });

    test('does nothing when no document is loaded', () async {
      state.reset();
      notifyCount = 0;

      await state.exportSelectedPages();

      expect(repo.exportPagesCallCount, 0);
    });

    test('delegates sorted page numbers to repository', () async {
      await state.exportSelectedPages();

      expect(repo.exportPagesCallCount, 1);
      expect(repo.lastExportedPages, [1, 3]);
    });

    test('sets exporting flag during export', () async {
      // We cannot easily observe intermediate state without a more complex
      // setup, but we can verify the final state is clean.
      await state.exportSelectedPages();

      expect(state.isExporting, isFalse);
      expect(state.exportProgress, isEmpty);
    });

    test('sets error on export failure', () async {
      repo.exportPagesError = Exception('disk full');

      await state.exportSelectedPages();

      expect(state.error, contains('disk full'));
      expect(state.isExporting, isFalse);
      expect(state.exportProgress, isEmpty);
    });

    test('notifies listeners multiple times during export', () async {
      await state.exportSelectedPages();

      // Multiple notifications: start, progress, success, cleanup.
      expect(notifyCount, greaterThanOrEqualTo(3));
    });
  });

  // -------------------------------------------------------------------------
  // Reset
  // -------------------------------------------------------------------------

  group('reset', () {
    setUp(() async {
      await state.loadDocument(fakePdfBytes, 'test.pdf');
      state.togglePage(1);
      notifyCount = 0;
    });

    test('clears document', () {
      state.reset();
      expect(state.hasDocument, isFalse);
      expect(state.document, isNull);
    });

    test('clears selection', () {
      state.reset();
      expect(state.selectedPages, isEmpty);
    });

    test('clears error', () async {
      repo.loadDocumentError = Exception('fail');
      await state.loadDocument(fakePdfBytes, 'bad.pdf');
      expect(state.error, isNotNull);

      state.reset();
      expect(state.error, isNull);
    });

    test('resets loading and exporting flags', () {
      state.reset();
      expect(state.isLoading, isFalse);
      expect(state.isExporting, isFalse);
      expect(state.exportProgress, isEmpty);
    });

    test('notifies listeners', () {
      state.reset();
      expect(notifyCount, 1);
    });
  });

  // -------------------------------------------------------------------------
  // dismissError
  // -------------------------------------------------------------------------

  group('dismissError', () {
    test('clears the error message', () async {
      repo.loadDocumentError = Exception('oops');
      await state.loadDocument(fakePdfBytes, 'bad.pdf');
      expect(state.error, isNotNull);

      notifyCount = 0;
      state.dismissError();

      expect(state.error, isNull);
      expect(notifyCount, 1);
    });

    test('is safe to call when there is no error', () {
      state.dismissError();
      expect(state.error, isNull);
    });
  });

  // -------------------------------------------------------------------------
  // pickAndLoad
  // -------------------------------------------------------------------------

  group('pickAndLoad', () {
    test('calls repository pickFile', () {
      state.pickAndLoad();
      expect(repo.pickFileCallCount, 1);
    });

    test('loads document when file is picked', () async {
      repo.pickFileBytes = fakePdfBytes;
      repo.pickFileName = 'picked.pdf';

      state.pickAndLoad();

      // Give the async load a tick to complete.
      await Future.delayed(Duration.zero);

      expect(state.hasDocument, isTrue);
      expect(repo.lastLoadedFileName, 'picked.pdf');
    });

    test('does not load when picker is cancelled (no bytes set)', () async {
      // pickFileBytes and pickFileName are both null -> callback not invoked.
      state.pickAndLoad();

      await Future.delayed(Duration.zero);

      expect(state.hasDocument, isFalse);
      expect(repo.loadDocumentCallCount, 0);
    });
  });
}
