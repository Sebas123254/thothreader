class PdfWordBounds {
  const PdfWordBounds({
    required this.text,
    required this.left,
    required this.right,
  });

  final String text;
  final double left;
  final double right;
}

class PdfLineTextJoiner {
  static String joinIfSpacedLetters(
    String originalText,
    List<PdfWordBounds> words,
  ) {
    final tokens = originalText.trim().split(RegExp(r'\s+'));
    final shortTokens = tokens.where((token) => token.runes.length <= 2).length;
    if (tokens.length < 4 ||
        shortTokens * 2 < tokens.length ||
        words.length < 2) {
      return originalText;
    }

    final gaps = [
      for (var index = 1; index < words.length; index++)
        words[index].left - words[index - 1].right,
    ];
    final orderedGaps = [...gaps]..sort();
    final smallestGap = orderedGaps.first;
    final largestGap = orderedGaps.last;
    if (largestGap <= smallestGap || largestGap < 2.5 * smallestGap) {
      return originalText;
    }

    var splitIndex = 0;
    var largestJump = double.negativeInfinity;
    for (var index = 0; index < orderedGaps.length - 1; index++) {
      final jump = orderedGaps[index + 1] - orderedGaps[index];
      if (jump > largestJump) {
        largestJump = jump;
        splitIndex = index;
      }
    }
    final threshold =
        (orderedGaps[splitIndex] + orderedGaps[splitIndex + 1]) / 2;

    final result = StringBuffer(words.first.text);
    for (var index = 1; index < words.length; index++) {
      if (gaps[index - 1] > threshold) result.write(' ');
      result.write(words[index].text);
    }
    return result.toString();
  }
}
