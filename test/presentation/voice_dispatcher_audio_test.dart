import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/domain/models/reading_session.dart';
import 'package:thothreader/domain/models/sentence.dart';
import 'package:thothreader/domain/services/voice_command_service.dart';
import 'package:thothreader/presentation/controllers/reader_controller.dart';
import 'package:thothreader/presentation/controllers/voice_dispatcher.dart';
import 'package:thothreader/presentation/providers/listen_mode_provider.dart';

import '../mocks/mock_tts_service.dart';

class _FakeVoiceService implements VoiceCommandService {
  final results = StreamController<VoiceRecognitionResult>.broadcast();

  @override
  Stream<VoiceRecognitionResult> listen() => results.stream;

  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> restartAfterCommand() async {}
}

void main() {
  test('ducks TTS in speaker mode and restores after voice stops', () async {
    final tts = MockTtsService();
    final reader = ReaderController(tts);
    final service = _FakeVoiceService();
    final dispatcher = VoiceDispatcher(
      service,
      reader,
      tts,
      () => ListenMode.speaker,
    );
    await reader.setSession(_session('La casa azul está junto al río.'));
    await reader.playOrResume();
    await dispatcher.start();

    service.results.add((text: 'ruido', isFinal: false));
    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(tts.setVolumes, [0.3]);
    await Future<void>.delayed(const Duration(milliseconds: 2100));
    expect(tts.setVolumes, [0.3, 1.0]);

    await dispatcher.stop();
    reader.dispose();
    await service.results.close();
    await tts.dispose();
  });

  test(
    'headphones mode neither filters nor ducks partial recognition',
    () async {
      final tts = MockTtsService();
      final reader = ReaderController(tts);
      final service = _FakeVoiceService();
      final dispatcher = VoiceDispatcher(
        service,
        reader,
        tts,
        () => ListenMode.headphones,
      );
      await reader.setSession(_session('La casa espera al lector.'));
      await reader.playOrResume();
      await dispatcher.start();

      service.results.add((text: 'espera', isFinal: false));
      await Future<void>.delayed(const Duration(milliseconds: 5));

      expect(reader.state.playerState, PlayerState.paused);
      expect(tts.setVolumes, isEmpty);

      await dispatcher.stop();
      reader.dispose();
      await service.results.close();
      await tts.dispose();
    },
  );
}

ReadingSession _session(String text) => ReadingSession(
  sentences: [
    Sentence(id: 0, text: text, startOffset: 0, endOffset: text.length),
  ],
  currentIndex: 0,
  status: ReadingStatus.idle,
  title: 'Test',
);
