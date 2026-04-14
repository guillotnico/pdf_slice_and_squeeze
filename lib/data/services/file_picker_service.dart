import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Result of picking a file: the raw bytes and the original file name.
class PickedFile {
  final Uint8List bytes;
  final String name;

  const PickedFile({required this.bytes, required this.name});
}

/// Opens the native browser file-picker dialog restricted to PDF files.
class FilePickerService {
  /// Shows the file picker. Returns a [PickedFile] or `null` if the user
  /// cancelled.
  void pick({required void Function(PickedFile file) onPicked}) {
    final input = web.document.createElement('input') as web.HTMLInputElement;
    input.type = 'file';
    input.accept = '.pdf';
    input.click();

    input.onchange = (web.Event e) {
      final files = input.files;
      if (files == null || files.length == 0) return;
      final file = files.item(0)!;
      _readFile(file, onPicked);
    }.toJS;
  }

  void _readFile(web.File file, void Function(PickedFile) onPicked) {
    final reader = web.FileReader();
    reader.readAsArrayBuffer(file);
    reader.onloadend = (web.Event e) {
      final result = reader.result;
      if (result == null) return;
      final jsBuffer = result as JSArrayBuffer;
      // Make a standalone copy so the ArrayBuffer cannot be detached later.
      final bytes = Uint8List.fromList(jsBuffer.toDart.asUint8List());
      onPicked(PickedFile(bytes: bytes, name: file.name));
    }.toJS;
  }
}
