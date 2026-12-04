import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

double speechRateForPlatform(
  double multiplier, {
  required bool isWeb,
  required TargetPlatform platform,
}) {
  if (isWeb) return multiplier;
  if (platform == TargetPlatform.android || platform == TargetPlatform.iOS) {
    return (0.5 * multiplier).clamp(0.1, 1.0).toDouble();
  }
  return multiplier;
}

/// Defines the contract for text-to-speech services.
abstract class TtsService {
  /// Starts speaking the given text.
  Future<void> speak(String text);

  /// Stops any current speech playback.
  Future<void> stop();

  /// Sets the speech rate (e.g., 1.0 for normal speed).
  /// @param rate The user-selected speed multiplier, typically 0.5 to 1.5.
  Future<void> setRate(double rate);

  /// Sets the TTS volume.
  Future<void> setVolume(double volume);

  /// Event fired when speech playback finishes.
  Stream<void> get onComplete;

  /// Event fired while speech is in progress, providing offsets of the current word.
  /// The map keys are word start offsets and values are word end offsets.
  Stream<Map<int, int>> get onProgress;
}

/// Implementation of TtsService using flutter_tts.
class FlutterTtsService implements TtsService {
  final FlutterTts _flutterTts = FlutterTts();

  final StreamController<void> _onCompleteController =
      StreamController<void>.broadcast();
  final StreamController<Map<int, int>> _onProgressController =
      StreamController<Map<int, int>>.broadcast();

  bool _isSpeaking = false;
  late final Future<void> _initialization;

  FlutterTtsService() {
    _initialization = _initialize();
  }

  /// Initializes the TTS engine and sets default parameters.
  Future<void> _initialize() async {
    _flutterTts.setErrorHandler((error) {
      final normalizedError = error.toLowerCase();
      if (normalizedError.contains('interrupted') ||
          normalizedError.contains('canceled')) {
        return;
      }
      debugPrint('TTS engine error: $error');
    });

    String? selectedLanguage;
    for (final language in ['es-MX', 'es-ES', 'es']) {
      try {
        final result = await _flutterTts.setLanguage(language);
        if (result == false) {
          debugPrint('TTS could not set language $language');
          continue;
        }
        selectedLanguage = language;
        break;
      } catch (error) {
        debugPrint('TTS failed to set language $language: $error');
      }
    }
    if (selectedLanguage == null) {
      throw StateError('TTS could not set a supported Spanish language');
    }
    debugPrint('TTS language: $selectedLanguage');
    await _flutterTts.setSpeechRate(
      speechRateForPlatform(
        1.0,
        isWeb: kIsWeb,
        platform: defaultTargetPlatform,
      ),
    );

    _flutterTts.setCompletionHandler(() {
      _isSpeaking = false;
      _onCompleteController.add(null);
    });

    _flutterTts.setProgressHandler((
      String text,
      int start,
      int end,
      String word,
    ) {
      _onProgressController.add({start: end});
    });
  }

  @override
  Stream<void> get onComplete => _onCompleteController.stream;

  @override
  Stream<Map<int, int>> get onProgress => _onProgressController.stream;

  @override
  Future<void> speak(String text) async {
    await _initialization;
    if (_isSpeaking) {
      await stop();
    }
    await _flutterTts.speak(text);
    _isSpeaking = true;
  }

  @override
  Future<void> stop() async {
    await _flutterTts.stop();
    _isSpeaking = false;
  }

  @override
  Future<void> setRate(double rate) async {
    await _initialization;
    await _flutterTts.setSpeechRate(
      speechRateForPlatform(
        rate,
        isWeb: kIsWeb,
        platform: defaultTargetPlatform,
      ),
    );
  }

  @override
  Future<void> setVolume(double volume) async {
    await _initialization;
    await _flutterTts.setVolume(volume);
  }
}
