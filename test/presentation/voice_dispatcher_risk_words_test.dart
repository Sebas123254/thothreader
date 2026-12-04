import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/domain/models/reading_session.dart';
import 'package:thothreader/domain/models/sentence.dart';
import 'package:thothreader/domain/services/voice_command_service.dart';
import 'package:thothreader/presentation/controllers/reader_controller.dart';
import 'package:thothreader/presentation/controllers/voice_dispatcher.dart';
import 'package:thothreader/presentation/providers/listen_mode_provider.dart';

import '../mocks/mock_tts_service.dart';

class _VoiceService implements VoiceCommandService {
  final results = StreamController<VoiceRecognitionResult>.broadcast();
  int restartCount = 0;

  @override
  Stream<VoiceRecognitionResult> listen() => results.stream;

  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> restartAfterCommand() async => restartCount++;
}

class _Harness {
  _Harness(ListenMode mode) {
    reader = ReaderController(tts);
    dispatcher = VoiceDispatcher(service, reader, tts, () => mode);
  }

  final tts = MockTtsService();
  final service = _VoiceService();
  late final ReaderController reader;
  late final VoiceDispatcher dispatcher;

  Future<void> start() async {
    await reader.setSession(
      ReadingSession(
        sentences: [
          Sentence(id: 0, text: 'La casa azul.', startOffset: 0, endOffset: 13),
        ],
        currentIndex: 0,
        status: ReadingStatus.idle,
        title: 'Prueba',
      ),
    );
    await reader.playOrResume();
    await dispatcher.start();
  }

  Future<void> emitPara({required bool isFinal}) async {
    service.results.add((text: 'para', isFinal: isFinal));
    await Future<void>.delayed(Duration.zero);
  }

  Future<void> dispose() async {
    await dispatcher.stop();
    reader.dispose();
    await service.results.close();
    await tts.dispose();
  }
}

void main() {
  test(
    'speaker mode requires final recognition for high-risk pause words',
    () async {
      final harness = _Harness(ListenMode.speaker);
      await harness.start();

      await harness.emitPara(isFinal: false);
      await harness.emitPara(isFinal: false);
      expect(harness.reader.state.playerState, PlayerState.playing);
      expect(harness.service.restartCount, 0);

      await harness.emitPara(isFinal: true);
      expect(harness.reader.state.playerState, PlayerState.paused);
      expect(harness.service.restartCount, 1);
      await harness.dispose();
    },
  );

  for (final isFinal in [false, true]) {
    test('headphones mode accepts para with isFinal=$isFinal', () async {
      final harness = _Harness(ListenMode.headphones);
      await harness.start();

      await harness.emitPara(isFinal: isFinal);
      expect(harness.reader.state.playerState, PlayerState.paused);
      expect(harness.service.restartCount, 1);
      await harness.dispose();
    });
  }
}
