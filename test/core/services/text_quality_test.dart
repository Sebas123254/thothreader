import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/core/services/text_quality.dart';

void main() {
  group('TextQuality.looksBroken', () {
    test('recognizes normal Spanish text as readable', () {
      expect(
        TextQuality.looksBroken(
          'Este es un texto normal en español para leer en voz alta.',
        ),
        isFalse,
      );
    });

    test('recognizes words joined together as suspicious', () {
      expect(
        TextQuality.looksBroken(
          'Eslapersonaqueconoceeltemayexplicaelcontenido.',
        ),
        isTrue,
      );
    });

    test('recognizes a single very long word as suspicious', () {
      expect(
        TextQuality.looksBroken('extraordinariamenteextensapalabra'),
        isTrue,
      );
    });

    test('treats empty text as readable', () {
      expect(TextQuality.looksBroken(' \n\t '), isFalse);
    });
  });
}
