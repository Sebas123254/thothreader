import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/domain/models/reading_session.dart';
import 'package:thothreader/domain/models/sentence.dart';
import 'package:thothreader/domain/models/voice_command.dart';
import 'package:thothreader/domain/services/voice_command_service.dart';
import 'package:thothreader/presentation/controllers/reader_controller.dart';
import 'package:thothreader/presentation/controllers/voice_dispatcher.dart';

import '../mocks/mock_tts_service.dart';

class FakeVoiceCommandService implements VoiceCommandService {
  final StreamController<VoiceCommand> _controller =
      StreamController<VoiceCommand>.broadcast();

  @override
  Stream<VoiceCommand> listen() => _controller.stream;

  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}

  void emit(VoiceCommand command) => _controller.add(command);

  Future<void> dispose() => _controller.close();
}

void main() {
  final commands = <(VoiceCommand, String)>[
    (VoiceCommand.pause, 'pause'),
    (VoiceCommand.resume, 'resume'),
    (VoiceCommand.repeat, 'repeat'),
    (VoiceCommand.previous, 'previous'),
    (VoiceCommand.next, 'next'),
  ];

  for (final (command, action) in commands) {
    test('dispatches $action to ReaderController', () async {
      final tts = MockTtsService();
      final controller = ReaderController(tts);
      final service = FakeVoiceCommandService();
      final dispatcher = VoiceDispatcher(service, controller);
      final sentences = List.generate(
        3,
        (index) => Sentence(
          id: index,
          text: 'Sentence $index',
          startOffset: 0,
          endOffset: 10,
        ),
      );
      await controller.setSession(
        ReadingSession(
          sentences: sentences,
          currentIndex: 0,
          status: ReadingStatus.idle,
          title: 'Test',
        ),
      );
      await controller.playOrResume();

      if (command == VoiceCommand.resume) {
        await controller.pause();
      } else if (command == VoiceCommand.previous) {
        await controller.next();
      }

      await dispatcher.start();
      service.emit(command);
      await Future<void>.delayed(Duration.zero);

      switch (command) {
        case VoiceCommand.pause:
          expect(controller.state.playerState, PlayerState.paused);
        case VoiceCommand.resume:
          expect(controller.state.playerState, PlayerState.playing);
          expect(tts.spokenTexts, ['Sentence 0', 'Sentence 0']);
        case VoiceCommand.repeat:
          expect(tts.spokenTexts, ['Sentence 0', 'Sentence 0']);
        case VoiceCommand.previous:
          expect(controller.state.currentIndex, 0);
          expect(tts.spokenTexts.last, 'Sentence 0');
        case VoiceCommand.next:
          expect(controller.state.currentIndex, 1);
          expect(tts.spokenTexts.last, 'Sentence 1');
      }

      await dispatcher.stop();
      controller.dispose();
      await service.dispose();
      await tts.dispose();
    });
  }
}
