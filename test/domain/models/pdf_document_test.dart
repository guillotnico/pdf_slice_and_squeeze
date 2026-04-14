import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_slicer/domain/models/pdf_document.dart';

void main() {
  group('PdfDocument', () {
    late PdfDocument document;

    setUp(() {
      document = PdfDocument(
        bytes: Uint8List.fromList([1, 2, 3]),
        fileName: 'report.pdf',
        pageCount: 5,
        thumbnails: List.generate(5, (i) => 'thumb_$i'),
      );
    });

    test('stores all constructor arguments', () {
      expect(document.bytes, hasLength(3));
      expect(document.fileName, 'report.pdf');
      expect(document.pageCount, 5);
      expect(document.thumbnails, hasLength(5));
    });

    test('exportFileName strips .pdf and appends _extract.pdf', () {
      expect(document.exportFileName, 'report_extract.pdf');
    });

    test('exportFileName is case-insensitive for .PDF extension', () {
      final upper = PdfDocument(
        bytes: Uint8List(0),
        fileName: 'DOCUMENT.PDF',
        pageCount: 1,
        thumbnails: ['t'],
      );
      expect(upper.exportFileName, 'DOCUMENT_extract.pdf');
    });

    test('exportFileName handles file without .pdf extension gracefully', () {
      final noExt = PdfDocument(
        bytes: Uint8List(0),
        fileName: 'my_file',
        pageCount: 1,
        thumbnails: ['t'],
      );
      expect(noExt.exportFileName, 'my_file_extract.pdf');
    });

    test('exportFileName handles file with dots in name', () {
      final dots = PdfDocument(
        bytes: Uint8List(0),
        fileName: 'report.v2.final.pdf',
        pageCount: 1,
        thumbnails: ['t'],
      );
      expect(dots.exportFileName, 'report.v2.final_extract.pdf');
    });
  });
}
