import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import 'package:pdf_slicer/domain/models/pdf_document.dart';
import 'package:pdf_slicer/domain/repositories/pdf_repository.dart';

/// Holds the entire UI state for the PDF Slicer screen and exposes actions
/// that the widgets can call.
///
/// Requires a [PdfRepository] to be injected, which makes this class fully
/// testable with a fake repository.
class PdfSlicerState extends ChangeNotifier {
  final PdfRepository _repository;

  PdfSlicerState({required PdfRepository repository})
      : _repository = repository;

  // -- Observable state ------------------------------------------------------

  PdfDocument? _document;
  PdfDocument? get document => _document;

  final Set<int> _selectedPages = {};
  Set<int> get selectedPages => Set.unmodifiable(_selectedPages);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isExporting = false;
  bool get isExporting => _isExporting;

  String _exportProgress = '';
  String get exportProgress => _exportProgress;

  String? _error;
  String? get error => _error;

  // -- Derived state ---------------------------------------------------------

  bool get hasDocument => _document != null;
  int get pageCount => _document?.pageCount ?? 0;
  bool get hasSelection => _selectedPages.isNotEmpty;
  bool get allSelected =>
      _selectedPages.isNotEmpty && _selectedPages.length == pageCount;

  /// Returns the selected page numbers in ascending order.
  List<int> get sortedSelection => (_selectedPages.toList()..sort());

  // -- Actions ---------------------------------------------------------------

  /// Opens the browser file picker and loads the chosen PDF.
  void pickAndLoad() {
    _repository.pickFile(
      onPicked: (Uint8List bytes, String name) => _loadDocument(bytes, name),
    );
  }

  /// Loads a PDF from [bytes] and populates thumbnails.
  /// Exposed for testing; prefer [pickAndLoad] in production code.
  Future<void> loadDocument(Uint8List bytes, String name) =>
      _loadDocument(bytes, name);

  Future<void> _loadDocument(Uint8List bytes, String name) async {
    _isLoading = true;
    _error = null;
    _document = null;
    _selectedPages.clear();
    notifyListeners();

    try {
      _document = await _repository.loadDocument(bytes, name);
    } catch (e) {
      _error = 'Failed to load PDF: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Toggles the selection state of a single page.
  void togglePage(int pageNumber) {
    if (_selectedPages.contains(pageNumber)) {
      _selectedPages.remove(pageNumber);
    } else {
      _selectedPages.add(pageNumber);
    }
    notifyListeners();
  }

  /// Selects all pages, or deselects all if every page is already selected.
  void toggleSelectAll() {
    if (allSelected) {
      _selectedPages.clear();
    } else {
      _selectedPages.clear();
      for (int i = 1; i <= pageCount; i++) {
        _selectedPages.add(i);
      }
    }
    notifyListeners();
  }

  /// Extracts selected pages and triggers a download.
  Future<void> exportSelectedPages() async {
    if (_document == null || !hasSelection) return;

    _isExporting = true;
    _exportProgress = 'Extracting pages...';
    _error = null;
    notifyListeners();

    try {
      _exportProgress = 'Building PDF...';
      notifyListeners();

      await _repository.exportPages(
        document: _document!,
        pageNumbers: sortedSelection,
      );

      _exportProgress = 'Download started!';
      notifyListeners();

      await Future.delayed(const Duration(seconds: 3));
      _exportProgress = '';
      _isExporting = false;
      notifyListeners();
    } catch (e) {
      _error = 'Export failed: $e';
      _exportProgress = '';
      _isExporting = false;
      notifyListeners();
    }
  }

  /// Resets everything so the user can load a new file.
  void reset() {
    _document = null;
    _selectedPages.clear();
    _isLoading = false;
    _isExporting = false;
    _exportProgress = '';
    _error = null;
    notifyListeners();
  }

  /// Dismisses the current error message.
  void dismissError() {
    _error = null;
    notifyListeners();
  }
}
