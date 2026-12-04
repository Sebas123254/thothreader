import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import 'package:thothreader/domain/models/reading_session.dart';
import 'package:thothreader/domain/models/sentence.dart';
import 'package:thothreader/presentation/controllers/reader_controller.dart';
import 'package:thothreader/presentation/providers/voice_command_providers.dart';
import 'package:thothreader/presentation/widgets/highlighted_sentence.dart';
import 'package:thothreader/presentation/widgets/reader_controls.dart';
import 'package:thothreader/presentation/widgets/voice_diagnostics_panel.dart';

/// A page for reading the PDF, featuring auto-scrolling, progress tracking, and word highlighting.
class ReaderPage extends ConsumerStatefulWidget {
  final ReadingSession? session;

  const ReaderPage({super.key, this.session});

  @override
  ConsumerState<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends ConsumerState<ReaderPage> {
  final ItemScrollController _itemScrollController = ItemScrollController();
  int? _pendingAutoScrollIndex;
  double? _sliderValue;
  bool _diagnosticsExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        ref.read(readerControllerProvider.notifier).setSession(widget.session),
      );
    });
  }

  @override
  void dispose() {
    unawaited(ref.read(voiceDispatcherProvider).stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ReaderState>(readerControllerProvider, (previous, next) {
      if (previous?.speedRate != next.speedRate) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Velocidad ${next.speedRate}x'),
              duration: const Duration(seconds: 1),
            ),
          );
      }

      if (previous?.currentIndex != next.currentIndex) {
        _pendingAutoScrollIndex = next.currentIndex;
      }

      final pendingIndex = _pendingAutoScrollIndex;
      if (pendingIndex != null &&
          pendingIndex == next.currentIndex &&
          next.playerState == PlayerState.playing) {
        _pendingAutoScrollIndex = null;
        _scheduleAutoScroll(pendingIndex);
      }
    });

    final readerState = ref.watch(readerControllerProvider);
    final controller = ref.read(readerControllerProvider.notifier);

    // Extract session data
    final activeSession = readerState.session ?? widget.session;
    if (activeSession == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lector')),
        body: Column(
          children: [
            if (kDebugMode)
              VoiceDiagnosticsPanel(
                isExpanded: _diagnosticsExpanded,
                onToggle: () => setState(
                  () => _diagnosticsExpanded = !_diagnosticsExpanded,
                ),
              ),
            const Expanded(child: Center(child: CircularProgressIndicator())),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: ReaderControls(
            onMicrophoneLongPress: kDebugMode
                ? () => setState(() => _diagnosticsExpanded = true)
                : null,
          ),
        ),
      );
    }

    final sentences = activeSession.sentences;
    final currentIndex = readerState.currentIndex;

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
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Column(
              children: [
                Text('Oración ${currentIndex + 1} de ${sentences.length}'),
                Slider(
                  value: sentences.isEmpty
                      ? 0
                      : (_sliderValue ??
                            currentIndex
                                .clamp(0, sentences.length - 1)
                                .toDouble()),
                  max: sentences.isEmpty
                      ? 0.0
                      : (sentences.length - 1).toDouble(),
                  onChanged: sentences.isEmpty
                      ? null
                      : (value) => setState(() => _sliderValue = value),
                  onChangeEnd: sentences.isEmpty
                      ? null
                      : (value) {
                          setState(() => _sliderValue = null);
                          controller.jumpTo(value.round());
                        },
                ),
              ],
            ),
          ),
          if (kDebugMode)
            VoiceDiagnosticsPanel(
              isExpanded: _diagnosticsExpanded,
              onToggle: () =>
                  setState(() => _diagnosticsExpanded = !_diagnosticsExpanded),
            ),
          // Sentence List
          Expanded(
            child: NotificationListener<UserScrollNotification>(
              onNotification: (notification) {
                if (notification.direction != ScrollDirection.idle) {
                  _pendingAutoScrollIndex = null;
                }
                return false;
              },
              child: ScrollablePositionedList.builder(
                itemScrollController: _itemScrollController,
                itemCount: sentences.length,
                itemBuilder: (context, index) {
                  final sentence = sentences[index];
                  final isCurrent = index == currentIndex;
                  final isRead = index < currentIndex;

                  int? currentStart;
                  int? currentEnd;
                  if (isCurrent) {
                    for (final entry
                        in readerState.currentWordOffsets.entries) {
                      if (entry.key >= 0 &&
                          entry.value >= entry.key &&
                          entry.value <= sentence.text.length) {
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
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: ReaderControls(
          onMicrophoneLongPress: kDebugMode
              ? () => setState(() => _diagnosticsExpanded = true)
              : null,
        ),
      ),
    );
  }

  void _scheduleAutoScroll(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_itemScrollController.isAttached) return;

      final state = ref.read(readerControllerProvider);
      if (state.currentIndex != index ||
          state.playerState != PlayerState.playing) {
        return;
      }

      unawaited(
        _itemScrollController.scrollTo(
          index: index,
          alignment: 0.2,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        ),
      );
    });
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
