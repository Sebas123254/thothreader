import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thothreader/core/services/tts_service.dart';
import 'package:thothreader/domain/models/reading_session.dart';

// --- State for TTS/Reading ---
enum PlayerState { stopped, playing, paused }

// --- Reader State ---
class ReaderState {
  final ReadingSession? session;
  final int currentIndex; // Index of the sentence being read
  final PlayerState playerState;
  final Map<int, int> currentWordOffsets; // {startOffset: endOffset}
  final double speedRate; // Current TTS rate

  ReaderState({
    this.session,
    this.currentIndex = 0,
    this.playerState = PlayerState.stopped,
    this.currentWordOffsets = const {},
    this.speedRate = 1.0,
  });

  ReaderState copyWith({
    ReadingSession? session,
    int? currentIndex,
    PlayerState? playerState,
    Map<int, int>? currentWordOffsets,
    double? speedRate,
  }) {
    return ReaderState(
      session: session ?? this.session,
      currentIndex: currentIndex ?? this.currentIndex,
      playerState: playerState ?? this.playerState,
      currentWordOffsets: currentWordOffsets ?? this.currentWordOffsets,
      speedRate: speedRate ?? this.speedRate,
    );
  }
}

/// The controller managing the reading session playback.
class ReaderController extends StateNotifier<ReaderState> {
  final TtsService _ttsService;

  // The actual stream controller from TtsService, used to manage stream subscriptions
  late StreamSubscription<void> _completeSubscription;
  late StreamSubscription<Map<int, int>> _progressSubscription;

  ReaderController(this._ttsService) : super(ReaderState()) {
    // Initial setup (e.g., setting up listeners)
    _completeSubscription = _ttsService.onComplete.listen((_) => _handleCompletion());
    _progressSubscription = _ttsService.onProgress.listen(_handleProgress);
  }

  @override
  void dispose() {
    _completeSubscription.cancel();
    _progressSubscription.cancel();
    super.dispose();
  }

  // --- Playback Logic ---

  /// Starts or resumes reading the current sentence.
  void playOrResume() {
    if (state.session == null || state.session!.sentences.isEmpty) return;

    final currentSentence = state.session!.sentences[state.currentIndex];
    if (state.playerState == PlayerState.playing) return; // Already playing

    _ttsService.stop(); // Ensure no prior speech is running

    // Update state to playing and reset progress
    state = state.copyWith(playerState: PlayerState.playing, currentWordOffsets: const {});

    // Speak the sentence
    _ttsService.speak(currentSentence.text);
  }

  /// Pauses the current reading session.
  void pause() {
    if (state.playerState != PlayerState.playing) return;
    _ttsService.stop();
    // State remains paused and index/word offsets are preserved implicitly by the TTS stop
    state = state.copyWith(playerState: PlayerState.paused);
  }

  /// Resumes reading from the paused state.
  void resume() {
    if (state.playerState != PlayerState.paused) return;
    // Simply call playOrResume which will speak from the current index
    playOrResume();
  }

  /// Jumps to the next sentence. If this was the last one, the session finishes.
  void next() {
    if (state.session == null) return;

    final nextIndex = state.currentIndex + 1;

    if (nextIndex >= state.session!.sentences.length) {
      // Finished the session
      state = state.copyWith(playerState: PlayerState.stopped);
      // Assuming a dedicated 'finished' state handling or relying on the UI
      // For now, we set index out of bounds or to max and stop.
      state = state.copyWith(currentIndex: nextIndex, playerState: PlayerState.stopped);
      return;
    }

    // Advance the index
    state = state.copyWith(
      currentIndex: nextIndex,
      playerState: PlayerState.stopped, // Stop playback when jumping
      currentWordOffsets: const {}, // Clear word progress
    );
    // Auto-play next sentence
    playOrResume();
  }

  /// Jumps to the previous sentence.
  void previous() {
    if (state.currentIndex == 0) return;

    // Go back one index and auto-play
    state = state.copyWith(
      currentIndex: state.currentIndex - 1,
      playerState: PlayerState.stopped,
      currentWordOffsets: const {},
    );
    playOrResume();
  }

  /// Repeats the current sentence.
  void jumpTo(int index) {
    if (index < 0 || index >= state.session!.sentences.length) return;
    state = state.copyWith(
      currentIndex: index,
      playerState: PlayerState.stopped,
      currentWordOffsets: const {},
    );
    playOrResume();
  }

  /// Sets the active reading session.
  void setSession(ReadingSession session) {
    _ttsService.stop();
    state = state.copyWith(
      session: session,
      currentIndex: session.currentIndex,
      playerState: PlayerState.stopped,
      currentWordOffsets: const {},
    );
  }

  // --- Rate Control ---

  /// Sets the TTS speaking rate.
  Future<void> setRate(double rate) async {
    _ttsService.setRate(rate);
    state = state.copyWith(speedRate: rate);
  }

  // --- Internal Handlers ---

  void _handleProgress(Map<int, int> offsets) {
    // Update the word offsets while speaking
    state = state.copyWith(currentWordOffsets: offsets);
  }

  void _handleCompletion() {
    if (state.playerState == PlayerState.playing) {
      // Playback finished successfully
      if (state.currentIndex < state.session!.sentences.length - 1) {
        // Auto-advance to the next sentence
        next();
      } else {
        // Last sentence finished
        state = state.copyWith(
          playerState: PlayerState.stopped,
          // currentIndex is already past the end, indicating finished
        );
      }
    }
  }
}

// --- Riverpod Provider ---

/// Provider for the TTS Service.
final ttsServiceProvider = Provider<TtsService>((ref) {
  return FlutterTtsService();
});

/// Provider for the Reader Controller.
final readerControllerProvider = StateNotifierProvider<ReaderController, ReaderState>((ref) {
  final ttsService = ref.watch(ttsServiceProvider);
  return ReaderController(ttsService);
});