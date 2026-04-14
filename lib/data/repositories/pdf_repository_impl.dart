import 'dart:typed_data';

import 'package:pdf_slicer/data/services/file_picker_service.dart';
import 'package:pdf_slicer/data/services/pdf_export_service.dart';
import 'package:pdf_slicer/data/services/pdf_render_service.dart';
import 'package:pdf_slicer/domain/models/pdf_document.dart';
import 'package:pdf_slicer/domain/repositories/pdf_repository.dart';

/// Production implementation of [PdfRepository] that delegates to the
/// JS-backed services for file picking, rendering, and exporting.
class PdfRepositoryImpl implements PdfRepository {
  final FilePickerService _filePicker;
  final PdfRenderService _renderer;
  final PdfExportService _exporter;

  PdfRepositoryImpl({
    FilePickerService? filePicker,
    PdfRenderService? renderer,
    PdfExportService? exporter,
  })  : _filePicker = filePicker ?? FilePickerService(),
        _renderer = renderer ?? PdfRenderService(),
        _exporter = exporter ?? PdfExportService();

  @override
  void pickFile({required FilePickedCallback onPicked}) {
    _filePicker.pick(
      onPicked: (PickedFile picked) => onPicked(picked.bytes, picked.name),
    );
  }

  @override
  Future<PdfDocument> loadDocument(Uint8List bytes, String fileName) async {
    final result = await _renderer.renderThumbnails(bytes);
    return PdfDocument(
      bytes: bytes,
      fileName: fileName,
      pageCount: result.pageCount,
      thumbnails: result.thumbnails,
    );
  }

  @override
  Future<void> exportPages({
    required PdfDocument document,
    required List<int> pageNumbers,
  }) async {
    await _exporter.exportPages(
      sourceBytes: document.bytes,
      pageNumbers: pageNumbers,
      outputFileName: document.exportFileName,
    );
  }
}
