import 'dart:js_interop';
import 'dart:typed_data';

import 'package:pdf_slicer/data/js/pdf_interop.dart';

/// Uses pdf-lib (via JS interop) to extract a subset of pages from a source
/// PDF and build a new PDF containing only those pages.
class PdfExportService {
  /// Extracts pages at the given 1-based [pageNumbers] from [sourceBytes] and
  /// returns the raw bytes of the new PDF.
  Future<void> exportPages({
    required Uint8List sourceBytes,
    required List<int> pageNumbers,
    required String outputFileName,
  }) async {
    // Convert 1-based page numbers to 0-based indices for JS.
    final jsIndices = pageNumbers.map((p) => (p - 1).toJS).toList().toJS;
    final jsBytes = sourceBytes.toJS;

    final resultBytes = await jsExtractPages(jsBytes, jsIndices).toDart;

    jsTriggerDownload(resultBytes, outputFileName.toJS);
  }
}
