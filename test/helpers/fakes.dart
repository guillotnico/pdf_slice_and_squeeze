import 'dart:typed_data';

import 'package:pdf_slicer/domain/models/pdf_document.dart';
import 'package:pdf_slicer/domain/repositories/pdf_repository.dart';

// ---------------------------------------------------------------------------
// Fixtures
// ---------------------------------------------------------------------------

/// Minimal fake PDF bytes (not a real PDF, just non-empty data for testing).
final Uint8List fakePdfBytes = Uint8List.fromList([0x25, 0x50, 0x44, 0x46]);

/// Builds a [PdfDocument] with predictable test data.
PdfDocument createTestDocument({
  int pageCount = 3,
  String fileName = 'test.pdf',
}) {
  return PdfDocument(
    bytes: fakePdfBytes,
    fileName: fileName,
    pageCount: pageCount,
    thumbnails: List.generate(pageCount, (i) => 'data:image/jpeg;base64,thumb$i'),
  );
}

// ---------------------------------------------------------------------------
// Fake repository
// ---------------------------------------------------------------------------

/// A fully controllable fake of [PdfRepository] for unit and widget tests.
///
/// Configure its behaviour via the public fields before calling the method
/// under test.
class FakePdfRepository implements PdfRepository {
  // -- pickFile --------------------------------------------------------------

  /// When set, [pickFile] will invoke the callback with these values.
  Uint8List? pickFileBytes;
  String? pickFileName;

  /// Number of times [pickFile] was called.
  int pickFileCallCount = 0;

  @override
  void pickFile({required FilePickedCallback onPicked}) {
    pickFileCallCount++;
    if (pickFileBytes != null && pickFileName != null) {
      onPicked(pickFileBytes!, pickFileName!);
    }
  }

  // -- loadDocument ----------------------------------------------------------

  /// The document that [loadDocument] will return. If null, it throws.
  PdfDocument? loadDocumentResult;

  /// Optional exception to throw instead of returning a result.
  Exception? loadDocumentError;

  /// Number of times [loadDocument] was called.
  int loadDocumentCallCount = 0;

  /// The last arguments passed to [loadDocument].
  Uint8List? lastLoadedBytes;
  String? lastLoadedFileName;

  @override
  Future<PdfDocument> loadDocument(Uint8List bytes, String fileName) async {
    loadDocumentCallCount++;
    lastLoadedBytes = bytes;
    lastLoadedFileName = fileName;

    if (loadDocumentError != null) throw loadDocumentError!;
    if (loadDocumentResult != null) return loadDocumentResult!;

    // Default: return a 3-page document.
    return createTestDocument(fileName: fileName);
  }

  // -- exportPages -----------------------------------------------------------

  /// Optional exception to throw.
  Exception? exportPagesError;

  /// Number of times [exportPages] was called.
  int exportPagesCallCount = 0;

  /// The last page numbers passed to [exportPages].
  List<int>? lastExportedPages;

  @override
  Future<void> exportPages({
    required PdfDocument document,
    required List<int> pageNumbers,
  }) async {
    exportPagesCallCount++;
    lastExportedPages = pageNumbers;

    if (exportPagesError != null) throw exportPagesError!;
  }

  // -- Reset -----------------------------------------------------------------

  /// Resets all counters and captured arguments.
  void resetCalls() {
    pickFileCallCount = 0;
    loadDocumentCallCount = 0;
    exportPagesCallCount = 0;
    lastLoadedBytes = null;
    lastLoadedFileName = null;
    lastExportedPages = null;
  }
}
