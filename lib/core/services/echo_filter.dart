import 'voice_command_parser.dart';

bool isEcho(
  String recognizedText,
  String currentSentence, [
  ({int start, int end})? currentWordRange,
]) {
  final recognizedWords = _words(recognizedText);
  if (recognizedWords.isEmpty) return false;

  var sentenceWords = _words(currentSentence);
  if (currentWordRange case final range?) {
    final beforeCurrent = _words(
      currentSentence.substring(
        0,
        range.start.clamp(0, currentSentence.length),
      ),
    ).length;
    final start = (beforeCurrent - 4).clamp(0, sentenceWords.length);
    final end = (beforeCurrent + 3).clamp(start, sentenceWords.length);
    sentenceWords = sentenceWords.sublist(start, end);
  }
  return recognizedWords.every(sentenceWords.contains);
}

List<String> _words(String text) {
  final normalized = VoiceCommandParser.normalize(text);
  return normalized.isEmpty ? <String>[] : normalized.split(' ');
}
