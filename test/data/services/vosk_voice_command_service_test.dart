import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/data/services/vosk_recognizer_client.dart';
import 'package:thothreader/data/services/vosk_voice_command_service.dart';
import 'package:thothreader/domain/models/voice_command_service_status.dart';
import 'package:thothreader/domain/services/voice_command_service.dart';

class _FakeVoskRecognizerClient implements VoskRecognizerClient {
  final StreamController<String> partialController =
      StreamController<String>.broadcast();
  final StreamController<String> resultController =
      StreamController<String>.broadcast();

  List<String>? initializedGrammar;
  bool started = false;
  int stopCalls = 0;
  int resetCalls = 0;
  Object? initError;

  @override
  Stream<String> get onPartial => partialController.stream;

  @override
  Stream<String> get onResult => resultController.stream;

  @override
  Future<void> ensureInitialized(List<String> grammar) async {
    if (initError != null) throw initError!;
    initializedGrammar = grammar;
  }

  @override
  Future<void> start({void Function(Object error)? onError}) async {
    started = true;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    started = false;
  }

  @override
  Future<void> reset() async {
    resetCalls++;
  }

  @override
  Future<void> dispose() async {
    await partialController.close();
    await resultController.close();
  }
}

void main() {
  group('VoskVoiceCommandService', () {
    test('starts, filters [unk], emits partial/final, resets, and stops', () async {
      final client = _FakeVoskRecognizerClient();
      final logs = <String>[];
      final service = VoskVoiceCommandService(
        client: client,
        diagnosticLogger: logs.add,
      );
      final emitted = <VoiceRecognitionResult>[];
      final sub = service.listen().listen(emitted.add);

      await service.start();
      expect(service.status.value, VoiceCommandServiceStatus.listening);
      expect(service.isActive, isTrue);
      expect(client.initializedGrammar, contains('[unk]'));

      client.partialController.add('{"partial": "[unk]"}');
      client.partialController.add('{"partial": "pausa"}');
      await Future<void>.delayed(Duration.zero);
      client.resultController.add('{"text": "siguiente"}');
      await Future<void>.delayed(Duration.zero);

      expect(emitted, [
        (text: 'pausa', isFinal: false),
        (text: 'siguiente', isFinal: true),
      ]);

      await service.restartAfterCommand();
      expect(client.resetCalls, 1);

      await service.stop();
      expect(service.status.value, VoiceCommandServiceStatus.off);
      expect(client.stopCalls, 1);
      expect(logs, isNotEmpty);

      await sub.cancel();
      await service.dispose();
    });

    test('sets error status and missing model message on model load failure', () async {
      final client = _FakeVoskRecognizerClient()
        ..initError = VoskModelLoadException('Asset not found');
      final service = VoskVoiceCommandService(client: client);

      await service.start();

      expect(service.status.value, VoiceCommandServiceStatus.error);
      expect(
        service.errorMessage.value,
        'Falta el modelo de voz. Revisa assets/models/README.md',
      );
      expect(service.isActive, isFalse);

      await service.dispose();
    });
  });
}
