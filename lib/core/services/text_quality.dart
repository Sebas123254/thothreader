class TextQuality {
  static double averageWordLength(String text) {
    final words = _words(text);
    if (words.isEmpty) return 0;
    final totalLength = words.fold<int>(
      0,
      (total, word) => total + word.runes.length,
    );
    return totalLength / words.length;
  }

  static bool looksBroken(String text) {
    final words = _words(text);
    if (words.isEmpty) return false;

    final longWords = words.where((word) => word.runes.length > 25).length;
    return averageWordLength(text) > 12 || longWords / words.length > 0.05;
  }

  static List<String> _words(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? [] : trimmed.split(RegExp(r'\s+'));
  }
}
