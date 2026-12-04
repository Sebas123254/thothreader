import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/core/services/voice_command_result_handler.dart';
import 'package:thothreader/domain/models/voice_command.dart';

void main() {
  group('VoiceCommandResultHandler', () {
    test('parses only words appended to an accumulated transcript', () {
      final handler = VoiceCommandResultHandler();

      expect(handler.process('oye', isFinal: false), isNull);
      expect(handler.process('oye espera', isFinal: true), VoiceCommand.pause);
    });

    test('reprocesses a revised partial word', () {
      final handler = VoiceCommandResultHandler();

      expect(handler.process('esp', isFinal: false), isNull);
      expect(handler.process('espera', isFinal: true), VoiceCommand.pause);
    });

    test('recognizes a phrase split across partial results', () {
      final handler = VoiceCommandResultHandler();

      expect(handler.process('otra', isFinal: false), isNull);
      expect(handler.process('otra vez', isFinal: true), VoiceCommand.repeat);
    });

    test('preserves the command cooldown across session resets', () {
      final handler = VoiceCommandResultHandler();

      expect(handler.process('pausa', isFinal: false), VoiceCommand.pause);
      handler.resetSession();
      expect(handler.process('pausa', isFinal: false), isNull);
    });
  });
}
