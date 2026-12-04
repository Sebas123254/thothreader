import 'dart:io';
import 'dart:typed_data';

Future<Uint8List?> readPdfFileBytes(String? path) async {
  if (path == null) return null;
  return File(path).readAsBytes();
}
