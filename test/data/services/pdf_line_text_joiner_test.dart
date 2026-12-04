import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/data/services/pdf_line_text_joiner.dart';

void main() {
  group('PdfLineTextJoiner', () {
    test('leaves normal body text unchanged', () {
      const text = 'Es la persona que conoce';
      final words = _words(
        ['Es', 'la', 'persona', 'que', 'conoce'],
        [1, 5, 1, 1],
      );

      expect(PdfLineTextJoiner.joinIfSpacedLetters(text, words), text);
    });

    test('joins spaced letters and keeps the gap between words', () {
      const text = 'A C T I V I D A D 3';
      final words = _words(
        ['A', 'C', 'T', 'I', 'V', 'I', 'D', 'A', 'D', '3'],
        [1, 1, 1, 1, 1, 1, 1, 1, 5],
      );

      expect(PdfLineTextJoiner.joinIfSpacedLetters(text, words), 'ACTIVIDAD 3');
    });

    test('joins only the small gaps in a mixed line', () {
      const text = 'A C T I VIDA D';
      final words = _words(['A', 'C', 'T', 'I', 'VIDA', 'D'], [1, 1, 1, 5, 5]);

      expect(PdfLineTextJoiner.joinIfSpacedLetters(text, words), 'ACTI VIDA D');
    });

    test('leaves a line with uniform gaps unchanged', () {
      const text = 'A C T I';
      final words = _words(['A', 'C', 'T', 'I'], [1, 1, 1]);

      expect(PdfLineTextJoiner.joinIfSpacedLetters(text, words), text);
    });
  });
}

List<PdfWordBounds> _words(List<String> texts, List<double> gaps) {
  var left = 0.0;
  return [
    for (var index = 0; index < texts.length; index++)
      if (index == 0)
        PdfWordBounds(text: texts[index], left: left, right: left + 1)
      else
        PdfWordBounds(
          text: texts[index],
          left: left += gaps[index - 1] + 1,
          right: left + 1,
        ),
  ];
}
