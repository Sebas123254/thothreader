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
    final Color textColor = Theme.of(context).colorScheme.onSurface
        .withValues(alpha: opacity);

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
    if (!isCurrent) {
      return [
        TextSpan(
          text: sentence.text,
          style: TextStyle(color: textColor),
        ),
      ];
    }

    final hasValidRange =
        currentStart != null &&
        currentEnd != null &&
        currentStart! >= 0 &&
        currentEnd! >= currentStart! &&
        currentEnd! <= sentence.text.length;
    final start = hasValidRange ? currentStart! : 0;
    final end = hasValidRange ? currentEnd! : sentence.text.length;

    if (start > 0) {
      spans.add(
        TextSpan(
          text: sentence.text.substring(0, start),
          style: TextStyle(color: textColor),
        ),
      );
    }

    spans.add(
      TextSpan(
        text: sentence.text.substring(start, end),
        style: TextStyle(
          backgroundColor: Theme.of(context).colorScheme.primary
              .withValues(alpha: 0.3),
          color: textColor,
        ),
      ),
    );

    if (end < sentence.text.length) {
      spans.add(
        TextSpan(
          text: sentence.text.substring(end),
          style: TextStyle(color: textColor),
        ),
      );
    }

    return spans;
  }
}
