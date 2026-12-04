import 'package:material_ui/material_ui.dart';
import 'package:thothreader/domain/models/sentence.dart';

/// Widget that displays a sentence with highlighting for the current word range.
class HighlightedSentence extends StatelessWidget {
  final Sentence sentence;
  final int? currentStart;
  final int? currentEnd;
  final bool isCurrent;
  final bool isRead;

  const HighlightedSentence({
    super.key,
    required this.sentence,
    this.currentStart,
    this.currentEnd,
    required this.isCurrent,
    required this.isRead,
  });

  @override
  Widget build(BuildContext context) {
    final double opacity = isRead ? 0.6 : 1.0;
    final Color textColor =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: opacity);

    return RichText(
      text: TextSpan(
        style: TextStyle(
          color: textColor,
          fontSize: 18,
          fontWeight: FontWeight.w400,
        ),
        children: _buildSpans(context, textColor),
      ),
    );
  }

  List<InlineSpan> _buildSpans(BuildContext context, Color textColor) {
    final List<InlineSpan> spans = [];
    int lastIndex = 0;

    // We only highlight if it's the current sentence and we have a valid range
    if (isCurrent && currentStart != null && currentEnd != null) {
      // Validate range
      if (currentStart! >= 0 &&
          currentStart! <= sentence.text.length &&
          currentEnd! >= currentStart! &&
          currentEnd! <= sentence.text.length) {
        // Add text before highlight
        if (currentStart! > lastIndex) {
          spans.add(TextSpan(
            text: sentence.text.substring(lastIndex, currentStart!),
            style: TextStyle(color: textColor),
          ));
        }

        // Add highlight
        spans.add(TextSpan(
          text: sentence.text.substring(currentStart!, currentEnd!),
          style: TextStyle(
            backgroundColor:
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ));

        lastIndex = currentEnd!;
      }
    }

    // Add remaining text
    if (lastIndex < sentence.text.length) {
      spans.add(TextSpan(
        text: sentence.text.substring(lastIndex),
        style: TextStyle(color: textColor),
      ));
    }

    return spans;
  }
}
