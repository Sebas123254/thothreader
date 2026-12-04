import 'package:thothreader/domain/models/sentence.dart';

class SentenceSplitter {
  static final Set<String> _abbreviations =
      'Dr. Dra. Sr. Sra. Srta. Prof. Lic. Ing. Arq. etc. pág. págs. vol. núm. '
              'aprox.'
          .split(' ')
          .toSet();

  static List<Sentence> splitIntoSentences(String text) {
    final normalized = _normalizeParagraphs(text);
    if (normalized.isEmpty) return [];

    final List<Sentence> sentences = [];
    final blocks = normalized.split('\n\n');
    var blockStart = 0;
    var id = 0;
    for (final block in blocks) {
      final (blockSentences, nextId) = _splitBlock(block, blockStart, id);
      sentences.addAll(blockSentences);
      id = nextId;
      blockStart += block.length + 2;
    }
    return sentences;
  }

  static String _normalizeParagraphs(String text) {
    final paragraphs = text
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split(RegExp(r'\n[ \t]*\n+'));
    final blocks = <String>[];

    for (final paragraph in paragraphs) {
      var regularLines = <String>[];
      for (final rawLine in paragraph.split('\n')) {
        final line = rawLine.trim().replaceAll(RegExp(r'\s+'), ' ');
        if (line.isEmpty) continue;
        if (_isTitle(line)) {
          if (regularLines.isNotEmpty) blocks.add(regularLines.join(' '));
          regularLines = [];
          blocks.add(line);
        } else {
          regularLines.add(line);
        }
      }
      if (regularLines.isNotEmpty) blocks.add(regularLines.join(' '));
    }

    return blocks.join('\n\n').trim();
  }

  static bool _isTitle(String line) =>
      RegExp(r'[A-Za-zÁÉÍÓÚÜÑáéíóúüñ]').hasMatch(line) &&
      line == line.toUpperCase() &&
      !RegExp(r'[.!?]$').hasMatch(line);

  static (List<Sentence>, int) _splitBlock(
    String normalized,
    int blockStart,
    int firstId,
  ) {
    final sentences = <Sentence>[];
    final boundaryPattern = RegExp(r'[.!?]+(?=\s|$)');

    int start = 0;
    var id = firstId;

    for (final match in boundaryPattern.allMatches(normalized)) {
      final end = match.end;
      final token = match.group(0)!;

      final isDecimalPoint =
          match.start > 0 &&
          end < normalized.length &&
          RegExp(r'\d').hasMatch(normalized[match.start - 1]) &&
          RegExp(r'\d').hasMatch(normalized[end]);
      final isAbbreviation = _abbreviations.contains(
        normalized.substring(start, end).split(' ').last,
      );
      if (token == '.' && (isDecimalPoint || isAbbreviation)) {
        continue;
      }

      final sentenceText = normalized.substring(start, end).trim();
      if (sentenceText.isNotEmpty) {
        sentences.add(
          Sentence(
            id: id++,
            text: sentenceText,
            startOffset: blockStart + start,
            endOffset: blockStart + end,
          ),
        );
      }
      start = end;
      while (start < normalized.length &&
          RegExp(r'\s').hasMatch(normalized[start])) {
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
            startOffset: blockStart + start,
            endOffset: blockStart + normalized.length,
          ),
        );
      }
    }

    return (sentences, id);
  }
}
