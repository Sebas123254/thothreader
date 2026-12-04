import 'package:flutter/foundation.dart';

import '../../domain/models/voice_command.dart';
import 'voice_command_parser.dart';

class VoiceCommandResultHandler {
  final Map<VoiceCommand, DateTime> _lastCommandAt = {};
  List<String> _lastProcessedWords = [];
  int _lastProcessedWordCount = 0;
  String? _lastStrictPartial;

  VoiceCommand? process(
    String text, {
    required bool isFinal,
    bool strictMode = false,
    void Function(String reason)? onDiscarded,
  }) {
    if (strictMode) {
      return _processStrict(text, isFinal: isFinal, onDiscarded: onDiscarded);
    }
    final fullResult = VoiceCommandParser.inspect(text);
    final words = fullResult.normalized.isEmpty
        ? <String>[]
        : fullResult.normalized.split(' ');
    final previousWords = _lastProcessedWords;
    final newWords = _newWords(words);
    final newResult = VoiceCommandParser.inspectNormalized(newWords.join(' '));
    final boundaryCommand = VoiceCommandParser.parseAcrossBoundary(
      previousWords,
      newWords,
    );
    final newCommand = newResult.command;
    final matches = <VoiceCommand>{?newCommand, ?boundaryCommand};
    final command = matches.length == 1 ? matches.single : null;

    debugPrint(
      'Voz cruda="$text" tipo=${isFinal ? 'final' : 'parcial'} '
      'normalizado="${fullResult.normalized}" tokens=${fullResult.tokens} '
      'nuevas=${newResult.tokens} comando=$command',
    );
    if (command == null) {
      if (newResult.isAmbiguous || matches.length > 1) {
        onDiscarded?.call('ambiguo');
      }
      return null;
    }

    final now = DateTime.now();
    final lastCommandAt = _lastCommandAt[command];
    if (lastCommandAt != null &&
        now.difference(lastCommandAt) < const Duration(milliseconds: 1500)) {
      onDiscarded?.call('cooldown');
      return null;
    }
    _lastCommandAt[command] = now;
    return command;
  }

  VoiceCommand? _processStrict(
    String text, {
    required bool isFinal,
    void Function(String reason)? onDiscarded,
  }) {
    final normalized = VoiceCommandParser.normalize(text);
    final command = VoiceCommandParser.parseStrict(text);
    final repeatedPartial =
        !isFinal && command != null && normalized == _lastStrictPartial;
    _lastStrictPartial = isFinal ? null : normalized;
    if (command == null || (!isFinal && !repeatedPartial)) {
      onDiscarded?.call(
        VoiceCommandParser.isAmbiguous(text) ? 'ambiguo' : 'parser estricto',
      );
      return null;
    }
    final now = DateTime.now();
    final lastCommandAt = _lastCommandAt[command];
    if (lastCommandAt != null &&
        now.difference(lastCommandAt) < const Duration(milliseconds: 1500)) {
      onDiscarded?.call('cooldown');
      return null;
    }
    _lastCommandAt[command] = now;
    return command;
  }

  void resetSession() {
    _lastProcessedWords = [];
    _lastProcessedWordCount = 0;
    resetStrictPartial();
  }

  void resetStrictPartial() => _lastStrictPartial = null;

  List<String> _newWords(List<String> words) {
    var firstNewWord = 0;
    if (_startsWith(words, _lastProcessedWords)) {
      firstNewWord = _lastProcessedWordCount;
    } else {
      firstNewWord = _commonPrefixLength(words, _lastProcessedWords);
    }
    _lastProcessedWords = List<String>.of(words);
    _lastProcessedWordCount = words.length;
    return words.skip(firstNewWord).toList();
  }

  bool _startsWith(List<String> words, List<String> prefix) {
    if (words.length < prefix.length) return false;
    for (var index = 0; index < prefix.length; index++) {
      if (words[index] != prefix[index]) return false;
    }
    return true;
  }

  int _commonPrefixLength(List<String> first, List<String> second) {
    var index = 0;
    while (index < first.length &&
        index < second.length &&
        first[index] == second[index]) {
      index++;
    }
    return index;
  }
}
