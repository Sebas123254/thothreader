import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/domain/models/reading_session.dart';
import 'package:thothreader/domain/models/sentence.dart';
import 'package:thothreader/presentation/controllers/reader_controller.dart';

import '../mocks/mock_tts_service.dart';

void main() {
  late MockTtsService ttsService;
  late ReaderController controller;

  ReadingSession createSession({int sentenceCount = 3}) {
    return ReadingSession(
      sentences: List.generate(
        sentenceCount,
        (index) => Sentence(
          id: index,
          text: 'Oración $index',
          startOffset: 0,
          endOffset: 10,
        ),
      ),
      currentIndex: 0,
      status: ReadingStatus.idle,
      title: 'Prueba',
    );
  }

  setUp(() {
    ttsService = MockTtsService();
    controller = ReaderController(ttsService);
  });

  tearDown(() async {
    controller.dispose();
    await ttsService.dispose();
  });

  test('sets the reading session', () async {
    final session = createSession();

    await controller.setSession(session);

    expect(controller.state.session, same(session));
    expect(controller.state.currentIndex, 0);
    expect(controller.state.playerState, PlayerState.stopped);
  });

  test('plays, pauses, and resumes the current sentence', () async {
    await controller.setSession(createSession());

    await controller.playOrResume();
    expect(controller.state.playerState, PlayerState.playing);
    expect(ttsService.spokenTexts, ['Oración 0']);

    await controller.pause();
    expect(controller.state.playerState, PlayerState.paused);

    await controller.resume();
    expect(controller.state.playerState, PlayerState.playing);
    expect(ttsService.spokenTexts, ['Oración 0', 'Oración 0']);
  });

  test('repeats the current sentence', () async {
    await controller.setSession(createSession());
    await controller.playOrResume();

    await controller.repeat();

    expect(ttsService.spokenTexts, ['Oración 0', 'Oración 0']);
    expect(controller.state.playerState, PlayerState.playing);
  });

  test('moves to the next and previous sentences', () async {
    await controller.setSession(createSession());

    await controller.next();
    expect(controller.state.currentIndex, 1);
    expect(ttsService.spokenTexts.last, 'Oración 1');

    await controller.previous();
    expect(controller.state.currentIndex, 0);
    expect(ttsService.spokenTexts.last, 'Oración 0');
  });

  test('slower and faster move one supported rate step', () async {
    await controller.slower();
    expect(controller.state.speedRate, 0.75);

    await controller.faster();
    expect(controller.state.speedRate, 1.0);

    await controller.faster();
    expect(controller.state.speedRate, 1.25);
    expect(ttsService.setRates, [0.75, 1.0, 1.25]);
  });

  test('rate commands stay within the supported endpoints', () async {
    await controller.setRate(0.5);
    ttsService.setRates.clear();
    await controller.slower();
    expect(controller.state.speedRate, 0.5);
    expect(ttsService.setRates, isEmpty);

    await controller.setRate(1.5);
    ttsService.setRates.clear();
    await controller.faster();
    expect(controller.state.speedRate, 1.5);
    expect(ttsService.setRates, isEmpty);
  });

  test(
    'keeps the last index valid when the final sentence completes',
    () async {
      await controller.setSession(createSession(sentenceCount: 2));
      await controller.playOrResume();
      await controller.next();

      ttsService.triggerComplete();
      await Future<void>.delayed(Duration.zero);

      expect(controller.state.currentIndex, 1);
      expect(controller.state.playerState, PlayerState.stopped);
    },
  );
}
