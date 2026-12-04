import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thothreader/core/services/tts_service.dart';
import 'package:thothreader/domain/models/reading_session.dart';

// --- State for TTS/Reading ---
enum PlayerState { stopped, playing, paused }

const List<double> readingSpeedRates = [0.5, 0.75, 1.0, 1.25, 1.5];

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

  late StreamSubscription<void> _completeSubscription;
  late StreamSubscription<Map<int, int>> _progressSubscription;

  ReaderController(this._ttsService) : super(ReaderState()) {
    // Initial setup (e.g., setting up listeners)
    _completeSubscription = _ttsService.onComplete.listen(
      (_) => _handleCompletion(),
    );
    _progressSubscription = _ttsService.onProgress.listen(_handleProgress);
  }

  ReaderState get currentState => state;

  @override
  void dispose() {
    _completeSubscription.cancel();
    _progressSubscription.cancel();
    super.dispose();
  }

  // --- Playback Logic ---

  /// Starts or resumes reading the current sentence.
  Future<void> playOrResume() async {
    final session = state.session;
    if (session == null || session.sentences.isEmpty) return;
    if (state.playerState == PlayerState.playing) return;

    final index = state.currentIndex.clamp(0, session.sentences.length - 1);
    state = state.copyWith(
      currentIndex: index,
      playerState: PlayerState.stopped,
      currentWordOffsets: const {},
    );
    await _ttsService.stop();
    if (!identical(state.session, session)) return;
    await _speakSentence(session, index);
  }

  /// Pauses the current reading session.
  Future<void> pause() async {
    if (state.playerState != PlayerState.playing) return;
    state = state.copyWith(playerState: PlayerState.paused);
    await _ttsService.stop();
  }

  /// Resumes reading from the paused state.
  Future<void> resume() async {
    if (state.playerState != PlayerState.paused) return;
    await playOrResume();
  }

  /// Jumps to the next sentence and stops at the last valid sentence.
  Future<void> next() async {
    final session = state.session;
    if (session == null || session.sentences.isEmpty) return;

    final lastIndex = session.sentences.length - 1;
    final currentIndex = state.currentIndex.clamp(0, lastIndex);
    if (currentIndex == lastIndex) {
      state = state.copyWith(
        currentIndex: lastIndex,
        playerState: PlayerState.stopped,
        currentWordOffsets: const {},
      );
      await _ttsService.stop();
      return;
    }

    state = state.copyWith(
      currentIndex: currentIndex + 1,
      playerState: PlayerState.stopped,
      currentWordOffsets: const {},
    );
    await playOrResume();
  }

  /// Jumps to the previous sentence.
  Future<void> previous() async {
    if (state.currentIndex <= 0) return;

    state = state.copyWith(
      currentIndex: state.currentIndex - 1,
      playerState: PlayerState.stopped,
      currentWordOffsets: const {},
    );
    await playOrResume();
  }

  /// Jumps to a sentence, if a session is available and the index is valid.
  Future<void> jumpTo(int index) async {
    final session = state.session;
    if (session == null ||
        session.sentences.isEmpty ||
        index < 0 ||
        index >= session.sentences.length) {
      return;
    }

    state = state.copyWith(
      currentIndex: index,
      playerState: PlayerState.stopped,
      currentWordOffsets: const {},
    );
    await playOrResume();
  }

  /// Repeats the current sentence.
  Future<void> repeat() async {
    final session = state.session;
    if (session == null || session.sentences.isEmpty) return;

    final index = state.currentIndex.clamp(0, session.sentences.length - 1);
    state = state.copyWith(
      currentIndex: index,
      playerState: PlayerState.stopped,
      currentWordOffsets: const {},
    );
    await _ttsService.stop();
    if (!identical(state.session, session)) return;
    await _speakSentence(session, index);
  }

  /// Sets the active reading session.
  Future<void> setSession(ReadingSession? session) async {
    state = ReaderState(
      session: session,
      currentIndex: session == null || session.sentences.isEmpty
          ? 0
          : session.currentIndex.clamp(0, session.sentences.length - 1),
      speedRate: state.speedRate,
    );
    await _ttsService.stop();
  }

  // --- Rate Control ---

  /// Sets the TTS speaking rate.
  Future<void> setRate(double rate) async {
    await _ttsService.setRate(rate);
    state = state.copyWith(speedRate: rate);
  }

  Future<void> slower() => _stepRate(-1);

  Future<void> faster() => _stepRate(1);

  Future<void> _stepRate(int step) async {
    final currentIndex = readingSpeedRates.indexOf(state.speedRate);
    final nextIndex = currentIndex + step;
    if (currentIndex < 0 ||
        nextIndex < 0 ||
        nextIndex >= readingSpeedRates.length) {
      return;
    }
    await setRate(readingSpeedRates[nextIndex]);
  }

  Future<void> _speakSentence(ReadingSession session, int index) async {
    state = state.copyWith(
      currentIndex: index,
      playerState: PlayerState.playing,
      currentWordOffsets: const {},
    );
    try {
      await _ttsService.speak(session.sentences[index].text);
    } catch (_) {
      state = state.copyWith(playerState: PlayerState.stopped);
      rethrow;
    }
  }

  // --- Internal Handlers ---

  void _handleProgress(Map<int, int> offsets) {
    // Update the word offsets while speaking
    state = state.copyWith(currentWordOffsets: offsets);
  }

  void _handleCompletion() {
    final session = state.session;
    if (state.playerState != PlayerState.playing ||
        session == null ||
        session.sentences.isEmpty) {
      return;
    }

    final lastIndex = session.sentences.length - 1;
    final currentIndex = state.currentIndex.clamp(0, lastIndex);
    if (currentIndex < lastIndex) {
      unawaited(next());
    } else {
      state = state.copyWith(
        currentIndex: lastIndex,
        playerState: PlayerState.stopped,
      );
    }
  }
}

// --- Riverpod Provider ---

/// Provider for the TTS Service.
final ttsServiceProvider = Provider<TtsService>((ref) {
  return FlutterTtsService();
});

/// Provider for the Reader Controller.
final readerControllerProvider =
    StateNotifierProvider<ReaderController, ReaderState>((ref) {
      final ttsService = ref.watch(ttsServiceProvider);
      return ReaderController(ttsService);
    });
