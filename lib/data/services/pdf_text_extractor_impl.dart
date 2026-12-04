import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

import 'dart:typed_data';

import 'pdf_text_extractor.dart';

class PdfTextExtractorImpl implements PdfTextExtractor {
  @override
  Future<String> extractText(Uint8List bytes) async {
    final document = sf.PdfDocument(inputBytes: bytes);
    try {
      return sf.PdfTextExtractor(document).extractText();
    } finally {
      document.dispose();
    }
  }
}
