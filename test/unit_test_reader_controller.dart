import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/data/services/reader_controller_impl.dart';
import 'package:thothreader/domain/models/sentence.dart';
import 'package:thothreader/domain/models/voice_command.dart';
import 'package:thothreader/domain/services/pdf_text_extractor.dart';
import 'package:thothreader/domain/services/tts_service.dart';
import 'package:thothreader/domain/services/voice_command_service.dart';

class _FakePdfTextExtractor implements PdfTextExtractor {
  @override
  Future<List<Sentence>> extract(String path) async => [];
}

class _FakeTtsService implements TtsService {
  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}
}

class _FakeVoiceCommandService implements VoiceCommandService {
  @override
  Stream<VoiceCommand> listen() => const Stream.empty();
}

void main() {
  group('ReaderControllerImpl Tests', () {
    late ReaderControllerImpl controller;

    setUp(() {
      controller = ReaderControllerImpl(
        extractor: _FakePdfTextExtractor(),
        tts: _FakeTtsService(),
        voice: _FakeVoiceCommandService(),
      );
    });

    test('Can instantiate and call lifecycle methods without throwing', () async {
      await controller.startReading('sample.pdf');
      await controller.pauseReading();
      await controller.resumeReading();
      await controller.repeatSentence();
      await controller.nextSentence();
      await controller.previousSentence();
    });
  });
}
