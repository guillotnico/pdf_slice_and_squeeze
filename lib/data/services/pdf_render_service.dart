import 'dart:js_interop';
import 'dart:typed_data';

import 'package:pdf_slicer/data/js/pdf_interop.dart';

/// Result of rendering a PDF: the total page count and a data-URL thumbnail
/// for each page.
class RenderResult {
  final int pageCount;
  final List<String> thumbnails;

  const RenderResult({required this.pageCount, required this.thumbnails});
}

/// Uses pdf.js (via JS interop) to render each page of a PDF document as a
/// JPEG thumbnail.
class PdfRenderService {
  /// Renders all pages and returns [RenderResult].
  /// [bytes] must be the raw content of a valid PDF file.
  Future<RenderResult> renderThumbnails(Uint8List bytes) async {
    final jsBytes = bytes.toJS;
    final result =
        (await jsRenderThumbnails(jsBytes).toDart) as ThumbnailResult;

    final count = result.count.toDartInt;
    final jsThumbs = result.thumbnails;

    final thumbnails = <String>[];
    for (int i = 0; i < count; i++) {
      thumbnails.add(jsThumbs[i].toDart);
    }

    return RenderResult(pageCount: count, thumbnails: thumbnails);
  }
}
