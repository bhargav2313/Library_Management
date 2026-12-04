import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

Future<({String name, String dataUrl})?> pickTransactionScreenshotImpl() async {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/*';
  final completer = Completer<({String name, String dataUrl})?>();

  input.onChange.listen((_) {
    final files = input.files;
    if (files == null || files.length == 0) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }
    final file = files.item(0)!;
    final reader = web.FileReader();
    reader.onLoadEnd.listen((_) {
      if (completer.isCompleted) return;
      if (reader.error != null) {
        completer.completeError(StateError('Failed to read image file.'));
        return;
      }
      final buffer = (reader.result as JSArrayBuffer?)?.toDart;
      if (buffer == null) {
        completer.complete(null);
        return;
      }
      final bytes = Uint8List.view(buffer);
      if (bytes.lengthInBytes > 900 * 1024) {
        completer.completeError(
          StateError('Screenshot image must be smaller than 900 KB.'),
        );
        return;
      }
      final mime = file.type.isNotEmpty ? file.type : 'image/png';
      final b64 = base64Encode(bytes);
      completer.complete((
        name: file.name,
        dataUrl: 'data:$mime;base64,$b64',
      ));
    });
    reader.readAsArrayBuffer(file);
  });

  input.click();
  return completer.future;
}
