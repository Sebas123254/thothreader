import '../../domain/services/reader_controller.dart';
import '../../domain/services/pdf_text_extractor.dart';
import '../../domain/services/tts_service.dart';
import '../../domain/services/voice_command_service.dart';

class ReaderControllerImpl implements ReaderController {
  final PdfTextExtractor extractor;
  final TtsService tts;
  final VoiceCommandService voice;

  ReaderControllerImpl({
    required this.extractor,
    required this.tts,
    required this.voice,
  });

  @override
  Future<void> startReading(String path) async {}

  @override
  Future<void> pauseReading() async {}

  @override
  Future<void> resumeReading() async {}

  @override
  Future<void> repeatSentence() async {}

  @override
  Future<void> previousSentence() async {}

  @override
  Future<void> nextSentence() async {}
}
