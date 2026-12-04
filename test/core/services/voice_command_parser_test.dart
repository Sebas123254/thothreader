import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/core/services/voice_command_parser.dart';
import 'package:thothreader/domain/models/voice_command.dart';

void main() {
  final chromeResults = <(String, VoiceCommand)>[
    ('Espera', VoiceCommand.pause),
    ('espera.', VoiceCommand.pause),
    (' Espera ', VoiceCommand.pause),
    ('ESPERA', VoiceCommand.pause),
    ('sigue', VoiceCommand.resume),
    ('Sigue leyendo', VoiceCommand.resume),
    ('repite', VoiceCommand.repeat),
    ('Repite por favor', VoiceCommand.repeat),
    ('atrás', VoiceCommand.previous),
    ('Atrás.', VoiceCommand.previous),
    ('otra vez', VoiceCommand.repeat),
    ('siguiente', VoiceCommand.next),
  ];

  group('VoiceCommandParser', () {
    for (final (text, expected) in chromeResults) {
      test('parses Chrome result "$text"', () {
        expect(VoiceCommandParser.parse(text), expected);
      });
    }

    test('normalizes accents while preserving ñ and spaces', () {
      expect(VoiceCommandParser.normalize('  NIÑO, ÁÉÍÓÚ Ü  '), 'niño aeiou u');
    });

    test('ignores filler phrases and words', () {
      expect(
        VoiceCommandParser.parse('por favor espera un momento'),
        VoiceCommand.pause,
      );
      expect(
        VoiceCommandParser.parse('oye ya repite porfa'),
        VoiceCommand.repeat,
      );
      expect(
        VoiceCommandParser.parse('a ver sigue leyendo'),
        VoiceCommand.resume,
      );
    });

    test('accepts common recognition variants', () {
      expect(VoiceCommandParser.parse('espere'), VoiceCommand.pause);
      expect(VoiceCommandParser.parse('esperar'), VoiceCommand.pause);
      expect(VoiceCommandParser.parse('sigo'), VoiceCommand.resume);
      expect(VoiceCommandParser.parse('continua'), VoiceCommand.resume);
      expect(VoiceCommandParser.parse('continuar'), VoiceCommand.resume);
      expect(VoiceCommandParser.parse('repita'), VoiceCommand.repeat);
      expect(VoiceCommandParser.parse('repite eso'), VoiceCommand.repeat);
      expect(VoiceCommandParser.parse('regresar'), VoiceCommand.previous);
      expect(VoiceCommandParser.parse('saltar'), VoiceCommand.next);
      expect(VoiceCommandParser.parse('adelante'), VoiceCommand.next);
    });

    test('tolerates one edit in longer vocabulary words', () {
      expect(VoiceCommandParser.parse('espra'), VoiceCommand.pause);
      expect(VoiceCommandParser.parse('sige'), VoiceCommand.resume);
    });

    test('requires complete phrase boundaries', () {
      expect(
        VoiceCommandParser.parse('sigueleyendo repite'),
        VoiceCommand.repeat,
      );
      expect(VoiceCommandParser.parse('otravez siguiente'), VoiceCommand.next);
    });

    test('rejects ambiguity, long unrelated text, and empty text', () {
      expect(VoiceCommandParser.parse('espera sigue'), isNull);
      expect(
        VoiceCommandParser.parse('El día de hoy voy a leer un libro'),
        isNull,
      );
      expect(VoiceCommandParser.parse(''), isNull);
    });
  });
}
