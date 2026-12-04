import 'package:thothreader/domain/models/sentence.dart';

class SentenceSplitter {
  static const Set<String> _abbreviations = {
    'Dr.',
    'Dra.',
    'Sr.',
    'Sra.',
    'Srta.',
    'Prof.',
    'Lic.',
    'Ing.',
    'Arq.',
    'etc.',
    'pág.',
    'págs.',
    'vol.',
    'núm.',
    'aprox.',
  };

  static List<Sentence> splitIntoSentences(String text) {
    final normalized = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (normalized.isEmpty) return [];

    final List<Sentence> sentences = [];
    final RegExp boundaryPattern = RegExp(r'[.!?]+(?=\s|$)');

    int start = 0;
    int id = 0;

    for (final match in boundaryPattern.allMatches(normalized)) {
      final end = match.end;
      final token = match.group(0)!;

      // Keep decimal or thousands-separated numbers (e.g. 1.000) intact.
      if (token == '.' &&
          match.start > 0 &&
          end < normalized.length &&
          RegExp(r'\d').hasMatch(normalized[match.start - 1]) &&
          RegExp(r'\d').hasMatch(normalized[end])) {
        continue;
      }

      // Keep known abbreviations intact.
      if (token == '.') {
        final segmentBefore = normalized.substring(start, end);
        final lastWord = segmentBefore.split(' ').last;
        if (_abbreviations.contains(lastWord)) {
          continue;
        }
      }

      final sentenceText = normalized.substring(start, end).trim();
      if (sentenceText.isNotEmpty) {
        sentences.add(
          Sentence(
            id: id++,
            text: sentenceText,
            startOffset: start,
            endOffset: end,
          ),
        );
      }
      start = end;
      while (start < normalized.length && normalized[start] == ' ') {
        start++;
      }
    }

    if (start < normalized.length) {
      final trailing = normalized.substring(start).trim();
      if (trailing.isNotEmpty) {
        sentences.add(
          Sentence(
            id: id++,
            text: trailing,
            startOffset: start,
            endOffset: normalized.length,
          ),
        );
      }
    }

    return sentences;
  }
}
