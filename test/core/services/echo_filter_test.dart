import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/core/services/echo_filter.dart';

void main() {
  group('isEcho', () {
    test('matches vocabulary words in the current word window', () {
      const sentence = 'La casa azul espera junto al río y sigue tranquila';
      final wordStart = sentence.indexOf('sigue');

      expect(
        isEcho('sigue', sentence, (start: wordStart, end: wordStart + 5)),
        isTrue,
      );
    });

    test('rejects a command absent from the sentence', () {
      expect(isEcho('espera', 'La casa azul junto al río'), isFalse);
    });

    test('uses the entire sentence when no word range is supplied', () {
      expect(isEcho('casa río', 'La casa azul junto al río'), isTrue);
      expect(isEcho('afuera', 'La casa azul junto al río'), isFalse);
    });

    test('does not classify empty recognition as echo', () {
      expect(isEcho('', 'La casa azul junto al río'), isFalse);
    });

    test('normalizes accents and case consistently', () {
      expect(isEcho('RÍO', 'La casa junto al rio'), isTrue);
    });
  });
}
