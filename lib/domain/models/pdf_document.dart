import 'dart:typed_data';

/// Represents a PDF document that has been loaded into memory with its
/// rendered page thumbnails.
class PdfDocument {
  /// Raw bytes of the original PDF file.
  final Uint8List bytes;

  /// Original file name as provided by the user.
  final String fileName;

  /// Total number of pages.
  final int pageCount;

  /// JPEG data-URL strings, one per page, used as thumbnail previews.
  final List<String> thumbnails;

  const PdfDocument({
    required this.bytes,
    required this.fileName,
    required this.pageCount,
    required this.thumbnails,
  });

  /// Builds the default output file name for an extraction.
  String get exportFileName {
    final base = fileName.replaceAll(RegExp(r'\.pdf$', caseSensitive: false), '');
    return '${base}_extract.pdf';
  }
}
