import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;
import 'package:thothreader/data/services/pdf_text_extractor_impl.dart';

void main() {
  test('extracts selectable text from PDF bytes', () async {
    final document = sf.PdfDocument();
    document.pages.add().graphics.drawString(
      'Texto de prueba.',
      sf.PdfStandardFont(sf.PdfFontFamily.helvetica, 12),
    );
    final bytes = Uint8List.fromList(await document.save());
    document.dispose();

    final text = await PdfTextExtractorImpl().extractText(bytes);

    expect(text, contains('Texto de prueba.'));
  });
}
