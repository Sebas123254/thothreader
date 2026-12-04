import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/core/services/sentence_splitter.dart';
import 'package:thothreader/core/services/text_cleaner.dart';

void main() {
  group('SentenceSplitter Tests', () {
    test('Splits basic sentences', () {
      final text = 'Hola mundo. ¿Cómo estás? ¡Qué bien!';
      final sentences = SentenceSplitter.splitIntoSentences(text);

      expect(sentences.length, 3);
      expect(sentences[0].text, 'Hola mundo.');
      expect(sentences[1].text, '¿Cómo estás?');
      expect(sentences[2].text, '¡Qué bien!');
    });

    test('Handles abbreviations (Dr., Sra.) correctly', () {
      final text = 'El Dr. García vino hoy. La Sra. López está aquí.';
      final sentences = SentenceSplitter.splitIntoSentences(text);

      expect(sentences.length, 2);
      expect(sentences[0].text, 'El Dr. García vino hoy.');
      expect(sentences[1].text, 'La Sra. López está aquí.');
    });

    test('Keeps an uppercase title separate from the following paragraph', () {
      final sentences = SentenceSplitter.splitIntoSentences(
        TextCleaner.cleanText(
          'ACTIVIDAD 3: C A P F I R ELE MENTOS\n'
          'Lee el texto y responde las preguntas.',
        ),
      );

      expect(sentences.length, 2);
      expect(sentences[0].text, 'ACTIVIDAD 3: C A P F I R ELE MENTOS');
      expect(sentences[1].text, 'Lee el texto y responde las preguntas.');
    });

    test('Handles numbers with dots (1.000)', () {
      final text = 'El precio es 1.000 euros. Es muy caro.';
      final sentences = SentenceSplitter.splitIntoSentences(text);

      expect(sentences.length, 2);
      expect(sentences[0].text, 'El precio es 1.000 euros.');
      expect(sentences[1].text, 'Es muy caro.');
    });

    test('Joins words split by hyphens at end of line', () {
      final text = 'Este es un texto con una\npalabra- \ntotalmente cortada.';
      final sentences = SentenceSplitter.splitIntoSentences(text);

      expect(sentences.length, 1);
      expect(
        sentences[0].text,
        'Este es un texto con una palabra- totalmente cortada.',
      );
    });

    test('Handles multiple punctuation types', () {
      final text = 'Punto. Exclamación! Pregunta?';
      final sentences = SentenceSplitter.splitIntoSentences(text);

      expect(sentences.length, 3);
    });

    test('Handles extra whitespace and newlines', () {
      final text = 'Oración 1. \n\n Oración 2. \n\n Oración 3.';
      final sentences = SentenceSplitter.splitIntoSentences(text);

      expect(sentences.length, 3);
      expect(sentences[0].text, 'Oración 1.');
      expect(sentences[1].text, 'Oración 2.');
      expect(sentences[2].text, 'Oración 3.');
    });
  });
}
