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

    test('strict mode requires a final or repeated complete command', () {
      final handler = VoiceCommandResultHandler();

      expect(
        handler.process('espera', isFinal: false, strictMode: true),
        isNull,
      );
      expect(
        handler.process('espera', isFinal: false, strictMode: true),
        VoiceCommand.pause,
      );
      expect(
        handler.process('por favor espera', isFinal: true, strictMode: true),
        isNull,
      );
    });

    test('reports strict parser and ambiguous-command discards', () {
      final handler = VoiceCommandResultHandler();
      final discarded = <String>[];

      expect(
        handler.process(
          'por favor espera',
          isFinal: true,
          strictMode: true,
          onDiscarded: discarded.add,
        ),
        isNull,
      );
      expect(
        handler.process(
          'espera sigue',
          isFinal: true,
          onDiscarded: discarded.add,
        ),
        isNull,
      );
      expect(discarded, ['parser estricto', 'ambiguo']);
    });

    test('reports cooldown discards', () {
      final handler = VoiceCommandResultHandler();
      final discarded = <String>[];

      expect(handler.process('pausa', isFinal: true), VoiceCommand.pause);
      handler.resetSession();
      expect(
        handler.process('pausa', isFinal: true, onDiscarded: discarded.add),
        isNull,
      );
      expect(discarded, ['cooldown']);
    });
  });
}
