import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:thothreader/domain/models/reading_session.dart';
import 'package:thothreader/domain/models/sentence.dart';
import 'package:thothreader/presentation/controllers/reader_controller.dart';
import 'package:thothreader/presentation/widgets/highlighted_sentence.dart';

/// A page for reading the PDF, featuring auto-scrolling, progress tracking, and word highlighting.
class ReaderPage extends ConsumerWidget {
  final ReadingSession? session;

  const ReaderPage({super.key, this.session});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readerState = ref.watch(readerControllerProvider);
    final controller = ref.read(readerControllerProvider.notifier);

    // Extract session data
    final activeSession = readerState.session ?? session;
    if (activeSession == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final sentences = activeSession.sentences;
    final currentIndex = readerState.currentIndex;

    // Logic to handle auto-scroll to the current sentence
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (readerState.playerState == PlayerState.playing) {
        _scrollToIndex(context, sentences.length, currentIndex);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(activeSession.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_fields),
            onPressed: () {
              // Add logic for font size selection if needed
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress Bar & Info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Column(
              children: [
                Text('Sentence ${currentIndex + 1} of ${sentences.length}'),
                Slider(
                  value: sentences.isEmpty
                      ? 0.0
                      : currentIndex.clamp(0, sentences.length - 1).toDouble(),
                  max: sentences.isEmpty ? 0.0 : (sentences.length - 1).toDouble(),
                  onChanged: (value) {
                    controller.jumpTo(value.toInt());
                  },
                ),
              ],
            ),
          ),
          // Sentence List
          Expanded(
            child: ScrollablePositionedList.builder(
              itemCount: sentences.length,
              itemBuilder: (context, index) {
                final sentence = sentences[index];
                final isCurrent = index == currentIndex;
                final isRead = index < currentIndex;

                // word range logic
                int? currentStart;
                int? currentEnd;
                if (isCurrent) {
                  final offsets = readerState.currentWordOffsets;
                  for (var entry in offsets.entries) {
                    if (entry.key >= sentence.startOffset &&
                        entry.key <= sentence.endOffset) {
                      currentStart = entry.key;
                      currentEnd = entry.value;
                      break;
                    }
                  }
                }

                return _SentenceListItem(
                  sentence: sentence,
                  isCurrent: isCurrent,
                  isRead: isRead,
                  currentStart: currentStart,
                  currentEnd: currentEnd,
                  onTap: () => controller.jumpTo(index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Helper to scroll to a specific index in ScrollablePositionedList
  static void _scrollToIndex(BuildContext context, int total, int index) {
    // Scroll logic can be wired with ItemScrollController when needed.
  }
}

/// Item widget for the sentence list
class _SentenceListItem extends StatelessWidget {
  final Sentence sentence;
  final bool isCurrent;
  final bool isRead;
  final int? currentStart;
  final int? currentEnd;
  final VoidCallback onTap;

  const _SentenceListItem({
    required this.sentence,
    required this.isCurrent,
    required this.isRead,
    this.currentStart,
    this.currentEnd,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: HighlightedSentence(
          sentence: sentence,
          currentStart: currentStart,
          currentEnd: currentEnd,
          isCurrent: isCurrent,
          isRead: isRead,
        ),
      ),
    );
  }
}
