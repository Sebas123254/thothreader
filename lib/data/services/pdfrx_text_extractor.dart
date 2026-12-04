import 'dart:typed_data';

import 'package:pdfrx/pdfrx.dart';

import 'pdf_text_extractor.dart';

class PdfrxTextExtractor implements PdfTextExtractor {
  @override
  Future<String> extractText(Uint8List bytes) async {
    final document = await PdfDocument.openData(bytes);
    try {
      final pageTexts = <String>[];
      for (final page in document.pages) {
        final pageText = await page.loadText();
        pageTexts.add(pageText?.fullText ?? '');
      }
      return pageTexts.join('\n\n');
    } finally {
      await document.dispose();
    }
  }
}
