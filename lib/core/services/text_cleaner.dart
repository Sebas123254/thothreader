class TextCleaner {
  static String cleanText(String text) {
    if (text.isEmpty) return '';

    final withLineEndings = text
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');
    final joinedHyphens = withLineEndings.replaceAll(
      RegExp(r'-[ \t]*\n[ \t]*'),
      '',
    );
    final pages = joinedHyphens.split('\f');
    final repeatedLines = _findRepeatedLines(pages);
    final cleanedPages = pages
        .map((page) => _cleanPage(page, repeatedLines))
        .where((page) => page.isNotEmpty)
        .toList();

    return cleanedPages.join('\n\n').replaceAllMapped(
      RegExp(r'(^|\n)[ \t]*[-•][ \t]*'),
      (match) {
        return match.group(1) == '\n' ? '. ' : '';
      },
    ).trim();
  }

  static Set<String> _findRepeatedLines(List<String> pages) {
    if (pages.length < 2) return {};

    final counts = <String, int>{};
    for (final page in pages) {
      final linesOnPage = <String>{};
      for (final line in page.split('\n')) {
        final key = _normalize(line);
        if (key.isNotEmpty && !RegExp(r'^\d+$').hasMatch(key)) {
          linesOnPage.add(key);
        }
      }
      for (final line in linesOnPage) {
        counts.update(line, (count) => count + 1, ifAbsent: () => 1);
      }
    }

    return counts.entries
        .where((entry) => entry.value * 2 > pages.length)
        .map((entry) => entry.key)
        .toSet();
  }

  static String _cleanPage(String page, Set<String> repeatedLines) {
    final lines = page.split('\n').where((line) {
      final trimmed = line.trim();
      return trimmed.isEmpty ||
          (!RegExp(r'^\d+$').hasMatch(trimmed) &&
              !repeatedLines.contains(_normalize(trimmed)));
    });
    final paragraphs = lines.join('\n').split(RegExp(r'\n[ \t]*\n+'));
    final cleaned = <String>[];

    for (final paragraph in paragraphs) {
      final lines = paragraph.split('\n');
      final buffer = StringBuffer();
      for (var index = 0; index < lines.length; index++) {
        if (index > 0) {
          final previousLine = lines[index - 1].trim();
          final nextLine = lines[index].trimLeft();
          final isBullet = RegExp(r'^[-•](?:[ \t]|$)').hasMatch(nextLine);
          buffer.write(
            isBullet || _isTitle(previousLine) || _isTitle(nextLine)
                ? '\n'
                : ' ',
          );
        }
        buffer.write(lines[index].trim());
      }
      final value = buffer.toString().replaceAll(RegExp(r'[ \t]+'), ' ').trim();
      if (value.isNotEmpty) cleaned.add(value);
    }

    return cleaned.join('\n\n');
  }

  static String _normalize(String line) =>
      line.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  static bool _isTitle(String line) =>
      RegExp(r'[A-Za-zÁÉÍÓÚÜÑáéíóúüñ]').hasMatch(line) &&
      line == line.toUpperCase() &&
      !RegExp(r'[.!?]$').hasMatch(line);
}
