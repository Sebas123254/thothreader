import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thothreader/domain/models/sentence.dart';
import 'package:thothreader/presentation/widgets/highlighted_sentence.dart';

void main() {
  const text = 'Hola mundo';

  Future<void> pumpHighlightedSentence(
    WidgetTester tester, {
    int? start,
    int? end,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HighlightedSentence(
            sentence: Sentence(
              id: 1,
              text: text,
              startOffset: 0,
              endOffset: text.length,
            ),
            currentStart: start,
            currentEnd: end,
            isCurrent: true,
            isRead: false,
          ),
        ),
      ),
    );
  }

  TextSpan highlightedSpan(WidgetTester tester) {
    final richText = tester.widget<RichText>(find.byType(RichText));
    final spans = (richText.text as TextSpan).children!.whereType<TextSpan>();
    return spans.singleWhere((span) => span.style?.backgroundColor != null);
  }

  testWidgets('highlights a valid word range with readable contrast', (
    tester,
  ) async {
    await pumpHighlightedSentence(tester, start: 5, end: 10);

    final highlighted = highlightedSpan(tester);
    final colorScheme = Theme.of(
      tester.element(find.byType(HighlightedSentence)),
    ).colorScheme;

    expect(highlighted.text, 'mundo');
    expect(
      highlighted.style?.backgroundColor,
      colorScheme.primary.withValues(alpha: 0.3),
    );
    expect(highlighted.style?.color, colorScheme.onSurface);
  });

  testWidgets('highlights the whole sentence for an invalid range', (
    tester,
  ) async {
    await pumpHighlightedSentence(tester, start: -1, end: 5);

    expect(highlightedSpan(tester).text, text);
  });

  testWidgets('highlights the whole sentence when no range is available', (
    tester,
  ) async {
    await pumpHighlightedSentence(tester);

    expect(highlightedSpan(tester).text, text);
  });
}
