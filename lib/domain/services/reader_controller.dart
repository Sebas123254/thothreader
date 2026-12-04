abstract class ReaderController {
  Future<void> startReading(String path);
  Future<void> pauseReading();
  Future<void> resumeReading();
  Future<void> repeatSentence();
  Future<void> previousSentence();
  Future<void> nextSentence();
}
