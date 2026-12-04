import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/data/services/vosk_text_and_grammar.dart';

void main() {
  group('extractVoskText', () {
    test('extracts partial and final text', () {
      expect(extractVoskText('{"partial": "pausa"}', isFinal: false), 'pausa');
      expect(
        extractVoskText('{"text": "siguiente"}', isFinal: true),
        'siguiente',
      );
    });

    test('returns null for empty, [unk]-only, and invalid JSON', () {
      expect(extractVoskText('{"partial": ""}', isFinal: false), isNull);
      expect(extractVoskText('{"text": "   "}', isFinal: true), isNull);
      expect(extractVoskText('{"partial": "[unk]"}', isFinal: false), isNull);
      expect(extractVoskText('{"text": "[unk] [unk]"}', isFinal: true), isNull);
      expect(extractVoskText('not valid json', isFinal: true), isNull);
      expect(extractVoskText('["pausa"]', isFinal: true), isNull);
    });

    test('strips [unk] tokens while keeping valid words', () {
      expect(
        extractVoskText('{"text": "[unk] pausa [unk]"}', isFinal: true),
        'pausa',
      );
    });
  });

  group('buildVoskGrammar', () {
    test('includes accented and unaccented vocabulary plus [unk] without duplicates', () {
      final grammar = buildVoskGrammar();
      expect(grammar, contains('espérate'));
      expect(grammar, contains('esperate'));
      expect(grammar, contains('continúa'));
      expect(grammar, contains('continua'));
      expect(grammar, contains('atrás'));
      expect(grammar, contains('atras'));
      for (final phrase in [
        'para',
        'parar',
        'pausar',
        'pausa',
        'detener',
        'detente',
        'alto',
        'espera',
        'espere',
        'esperar',
        'continua',
        'continúa',
        'continuar',
        'sigue',
        'seguir',
        'sigue leyendo',
        'más lento',
        'mas lento',
        'más despacio',
        'mas despacio',
        'lento',
        'despacio',
        'baja la velocidad',
        'más rápido',
        'mas rapido',
        'más rápida',
        'mas rapida',
        'rápido',
        'rapido',
        'acelera',
        'sube la velocidad',
      ]) {
        expect(grammar, contains(phrase));
      }
      expect(grammar, contains('[unk]'));
      expect(grammar.toSet().length, grammar.length);
    });
  });
}
