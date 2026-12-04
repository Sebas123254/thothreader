import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/core/services/voice_command_parser.dart';
import 'package:thothreader/domain/models/voice_command.dart';

void main() {
  final phrases = <(String, VoiceCommand)>[
    ('para', VoiceCommand.pause),
    ('parar', VoiceCommand.pause),
    ('pausar', VoiceCommand.pause),
    ('pausa', VoiceCommand.pause),
    ('detener', VoiceCommand.pause),
    ('detente', VoiceCommand.pause),
    ('alto', VoiceCommand.pause),
    ('espera', VoiceCommand.pause),
    ('espere', VoiceCommand.pause),
    ('esperar', VoiceCommand.pause),
    ('continua', VoiceCommand.resume),
    ('continúa', VoiceCommand.resume),
    ('continuar', VoiceCommand.resume),
    ('sigue', VoiceCommand.resume),
    ('seguir', VoiceCommand.resume),
    ('sigue leyendo', VoiceCommand.resume),
    ('más lento', VoiceCommand.slower),
    ('mas lento', VoiceCommand.slower),
    ('más despacio', VoiceCommand.slower),
    ('mas despacio', VoiceCommand.slower),
    ('lento', VoiceCommand.slower),
    ('despacio', VoiceCommand.slower),
    ('baja la velocidad', VoiceCommand.slower),
    ('más rápido', VoiceCommand.faster),
    ('mas rapido', VoiceCommand.faster),
    ('más rápida', VoiceCommand.faster),
    ('mas rapida', VoiceCommand.faster),
    ('rápido', VoiceCommand.faster),
    ('rapido', VoiceCommand.faster),
    ('acelera', VoiceCommand.faster),
    ('sube la velocidad', VoiceCommand.faster),
  ];

  group('VoiceCommandParser extended vocabulary', () {
    for (final (phrase, expected) in phrases) {
      test('parses "$phrase" in original and uppercase forms', () {
        expect(VoiceCommandParser.parse(phrase), expected);
        expect(VoiceCommandParser.parse(phrase.toUpperCase()), expected);
      });
    }

    test('matches complete phrases and rejects long or ambiguous speech', () {
      expect(VoiceCommandParser.parse('para'), VoiceCommand.pause);
      expect(VoiceCommandParser.parse('es para todos los alumnos'), isNull);
      expect(VoiceCommandParser.parse('más lento más rápido'), isNull);
      expect(
        VoiceCommandParser.inspect('más lento rápido').isAmbiguous,
        isTrue,
      );
    });

    test('exposes normalized high-risk words', () {
      expect(VoiceCommandParser.highRiskWords, ['para']);
      expect(VoiceCommandParser.containsHighRiskWord('PARA'), isTrue);
      expect(VoiceCommandParser.containsHighRiskWord('separado'), isFalse);
    });
  });
}
