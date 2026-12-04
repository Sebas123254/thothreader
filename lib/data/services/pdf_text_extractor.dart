import 'dart:typed_data';

abstract class PdfTextExtractor {
  Future<String> extractText(Uint8List bytes);
}
