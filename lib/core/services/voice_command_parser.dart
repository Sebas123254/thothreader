import '../../domain/models/voice_command.dart';

typedef VoiceCommandParseResult = ({
  String normalized,
  List<String> tokens,
  VoiceCommand? command,
  bool isAmbiguous,
});

class VoiceCommandParser {
  static const List<String> highRiskWords = ['para'];

  static const Map<VoiceCommand, List<String>> _rawVocabulary = {
    VoiceCommand.pause: [
      'espera',
      'espérate',
      'espere',
      'esperar',
      'espera un momento',
      'pausa',
      'alto',
      'detente',
      'para',
      'parar',
      'pausar',
      'detener',
    ],
    VoiceCommand.resume: [
      'sigue',
      'sigo',
      'continua',
      'continúa',
      'continuar',
      'seguir',
      'sigue leyendo',
    ],
    VoiceCommand.slower: [
      'más lento',
      'más despacio',
      'lento',
      'despacio',
      'baja la velocidad',
    ],
    VoiceCommand.faster: [
      'más rápido',
      'más rápida',
      'rápido',
      'acelera',
      'sube la velocidad',
    ],
    VoiceCommand.repeat: [
      'repite',
      'repita',
      'repetir',
      'repite eso',
      'otra vez',
      'de nuevo',
    ],
    VoiceCommand.previous: ['atrás', 'anterior', 'regresa', 'regresar'],
    VoiceCommand.next: ['siguiente', 'salta', 'saltar', 'adelante'],
  };

  static final Map<VoiceCommand, List<List<String>>> _vocabulary = {
    for (final entry in _rawVocabulary.entries)
      entry.key: _normalizeExpressions(entry.value),
  };

  static Iterable<String> get vocabularyPhrases sync* {
    for (final expressions in _rawVocabulary.values) {
      yield* expressions;
    }
  }

  static final List<List<String>> _fillers = _normalizeExpressions([
    'por favor',
    'ya',
    'oye',
    'a ver',
    'un momento',
    'porfa',
  ]);

  static List<List<String>> _normalizeExpressions(List<String> expressions) =>
      expressions
          .map(normalize)
          .map((expression) => expression.split(' '))
          .toList(growable: false);

  static String normalize(String text) => text
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u')
      .replaceAll('ü', 'u')
      .replaceAll(RegExp(r'[^\p{L}\s]', unicode: true), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static bool containsHighRiskWord(String text) {
    final normalized = normalize(text);
    if (normalized.isEmpty) return false;
    return normalized.split(' ').any(highRiskWords.contains);
  }

  static VoiceCommand? parse(String text) => inspect(text).command;

  static VoiceCommand? parseStrict(String text) {
    final normalized = normalize(text);
    if (normalized.isEmpty) return null;
    final words = normalized.split(' ');
    final matches = <VoiceCommand>{};
    for (final entry in _vocabulary.entries) {
      if (entry.value.any(
        (expression) =>
            expression.length == words.length &&
            _matchesAt(words, 0, expression),
      )) {
        matches.add(entry.key);
      }
    }
    return matches.length == 1 ? matches.single : null;
  }

  static bool isAmbiguous(String text) {
    final normalized = normalize(text);
    final words = normalized.isEmpty ? <String>[] : normalized.split(' ');
    return _matchingCommands(_removeFillers(words)).length > 1;
  }

  static VoiceCommandParseResult inspect(String text) =>
      inspectNormalized(normalize(text));

  static VoiceCommand? parseAcrossBoundary(
    List<String> previousWords,
    List<String> newWords,
  ) {
    final matches = <VoiceCommand>{};
    for (final entry in _vocabulary.entries) {
      for (final phrase in entry.value.where((item) => item.length > 1)) {
        for (var split = 1; split < phrase.length; split++) {
          if (_matchesBoundary(previousWords, newWords, phrase, split)) {
            matches.add(entry.key);
          }
        }
      }
    }
    return matches.length == 1 ? matches.single : null;
  }

  static VoiceCommandParseResult inspectNormalized(String normalized) {
    final words = normalized.isEmpty ? <String>[] : normalized.split(' ');
    final tokens = _removeFillers(words);
    final matches = _matchingCommands(tokens);
    return (
      normalized: normalized,
      tokens: tokens,
      command: matches.length == 1 ? matches.single : null,
      isAmbiguous: matches.length > 1,
    );
  }

  static List<String> _removeFillers(List<String> words) {
    final tokens = <String>[];
    var index = 0;
    while (index < words.length) {
      List<String>? filler;
      for (final candidate in _fillers) {
        if (_matchesAt(words, index, candidate)) {
          filler = candidate;
          break;
        }
      }
      if (filler == null) {
        tokens.add(words[index]);
        index++;
      } else {
        index += filler.length;
      }
    }
    return tokens;
  }

  static Set<VoiceCommand> _matchingCommands(List<String> tokens) {
    if (tokens.isEmpty || tokens.length > 3) return <VoiceCommand>{};
    final matches = <VoiceCommand>{};
    for (final entry in _vocabulary.entries) {
      if (entry.value.any(
        (expression) => _matchesExpression(tokens, expression),
      )) {
        matches.add(entry.key);
      }
    }
    return matches;
  }

  static bool _matchesExpression(List<String> words, List<String> expression) {
    for (var start = 0; start <= words.length - expression.length; start++) {
      if (expression.length == 1) {
        if (_matchesWord(words[start], expression.single)) return true;
      } else if (_matchesAt(words, start, expression)) {
        return true;
      }
    }
    return false;
  }

  static bool _matchesAt(List<String> words, int start, List<String> phrase) {
    if (start + phrase.length > words.length) return false;
    for (var offset = 0; offset < phrase.length; offset++) {
      if (words[start + offset] != phrase[offset]) return false;
    }
    return true;
  }

  static bool _matchesBoundary(
    List<String> previousWords,
    List<String> newWords,
    List<String> phrase,
    int split,
  ) {
    if (previousWords.length < split ||
        newWords.length < phrase.length - split) {
      return false;
    }
    for (var index = 0; index < split; index++) {
      if (previousWords[previousWords.length - split + index] !=
          phrase[index]) {
        return false;
      }
    }
    for (var index = split; index < phrase.length; index++) {
      if (newWords[index - split] != phrase[index]) return false;
    }
    return true;
  }

  static bool _matchesWord(String word, String vocabularyWord) {
    if (word == vocabularyWord) return true;
    if (word.length < 5 && vocabularyWord.length < 5) return false;
    return _oneEditAway(word, vocabularyWord);
  }

  static bool _oneEditAway(String first, String second) {
    if ((first.length - second.length).abs() > 1) return false;
    var firstIndex = 0;
    var secondIndex = 0;
    var differences = 0;
    while (firstIndex < first.length && secondIndex < second.length) {
      if (first[firstIndex] == second[secondIndex]) {
        firstIndex++;
        secondIndex++;
        continue;
      }
      differences++;
      if (differences > 1) return false;
      if (first.length >= second.length) firstIndex++;
      if (second.length >= first.length) secondIndex++;
    }
    if (firstIndex < first.length || secondIndex < second.length) {
      differences++;
    }
    return differences <= 1;
  }
}
