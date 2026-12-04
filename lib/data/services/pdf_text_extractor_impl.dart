import 'dart:typed_data';

import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

import '../../core/services/text_cleaner.dart';
import 'pdf_line_text_joiner.dart';
import 'pdf_text_extractor.dart';

class PdfTextExtractorImpl implements PdfTextExtractor {
  @override
  Future<String> extractText(Uint8List bytes) async {
    final document = sf.PdfDocument(inputBytes: bytes);
    try {
      final lines = sf.PdfTextExtractor(document).extractTextLines();
      final pages = List.generate(document.pages.count, (_) => <sf.TextLine>[]);
      for (final line in lines) {
        if (line.pageIndex < 0 || line.pageIndex >= pages.length) {
          throw StateError('PDF text line has an invalid page index.');
        }
        pages[line.pageIndex].add(line);
      }

      return TextCleaner.cleanText(pages.map(_formatPage).join('\f'));
    } finally {
      document.dispose();
    }
  }

  static String _formatPage(List<sf.TextLine> lines) {
    final buffer = StringBuffer();
    double? previousBottom;
    var previousFontSize = 0.0;

    for (final line in lines) {
      final text = PdfLineTextJoiner.joinIfSpacedLetters(
        line.text,
        line.wordCollection
            .map(
              (word) => PdfWordBounds(
                text: word.text,
                left: word.bounds.left,
                right: word.bounds.right,
              ),
            )
            .toList(),
      );
      if (text.isEmpty) continue;

      if (previousBottom != null) {
        final gap = line.bounds.top - previousBottom;
        buffer.write(gap > 1.5 * previousFontSize ? '\n\n' : '\n');
      }
      buffer.write(text);
      previousBottom = line.bounds.bottom;
      previousFontSize = line.fontSize;
    }

    return buffer.toString();
  }
}
