import 'dart:typed_data';

import 'package:pdf_slicer/domain/models/pdf_document.dart';

/// Callback signature for receiving a picked file from the browser.
typedef FilePickedCallback = void Function(Uint8List bytes, String fileName);

/// Contract for all PDF operations: picking, loading, and exporting.
///
/// The domain layer depends only on this abstraction. The concrete
/// implementation lives in the data layer and wires up the JS interop
/// services.
abstract class PdfRepository {
  /// Opens the browser file picker. When the user selects a file,
  /// [onPicked] is called with the raw bytes and file name.
  void pickFile({required FilePickedCallback onPicked});

  /// Loads a PDF from raw [bytes], renders thumbnails, and returns a
  /// fully populated [PdfDocument].
  Future<PdfDocument> loadDocument(Uint8List bytes, String fileName);

  /// Extracts the given 1-based [pageNumbers] from [document] and triggers
  /// a browser download of the resulting PDF.
  Future<void> exportPages({
    required PdfDocument document,
    required List<int> pageNumbers,
  });
}
