import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';

/// Defines the contract for text-to-speech services.
abstract class TtsService {
  /// Starts speaking the given text.
  void speak(String text);

  /// Stops any current speech playback.
  void stop();

  /// Sets the speech rate (e.g., 1.0 for normal speed).
  /// @param rate The desired rate, typically a value between 0.5 and 2.0.
  void setRate(double rate);

  /// Event fired when speech playback finishes.
  Stream<void> get onComplete;

  /// Event fired while speech is in progress, providing offsets of the current word.
  /// The map keys are word start offsets and values are word end offsets.
  Stream<Map<int, int>> get onProgress;
}

/// Implementation of TtsService using flutter_tts.
class FlutterTtsService implements TtsService {
  final FlutterTts _flutterTts = FlutterTts();
  
  // State variables
  late StreamController<void> _onCompleteController;
  late StreamController<Map<int, int>> _onProgressController;

  // Current TTS state
  bool _isSpeaking = false;
  late double _currentRate;

  FlutterTtsService() {
    _onCompleteController = StreamController<void>();
    _onProgressController = StreamController<Map<int, int>>();
    
    // Set default language
    _initialize();
  }

  /// Initializes the TTS engine and sets default parameters.
  Future<void> _initialize() async {
    // Set locale to Mexican Spanish
    await _flutterTts.setLanguage('es-MX');
    _currentRate = 1.0;
    await _flutterTts.setSpeechRate(_currentRate);
    
    // Setup listeners for progress and completion
    _flutterTts.setCompletionHandler(() {
      _isSpeaking = false;
      _onCompleteController.add(null);
    });

    _flutterTts.setProgressHandler((String text, int start, int end, String word) {
      _onProgressController.add({start: end});
    });
    
    _isSpeaking = false;
  }

  @override
  Stream<void> get onComplete => _onCompleteController.stream;

  @override
  Stream<Map<int, int>> get onProgress => _onProgressController.stream;

  @override
  void speak(String text) async {
    if (_isSpeaking) {
      // If already speaking, stop it first
      stop();
      // Re-initialize to ensure state is clean for the new speak call
      await _initialize(); 
    }
    await _flutterTts.speak(text);
    _isSpeaking = true;
  }

  @override
  void stop() {
    if (_isSpeaking) {
      _flutterTts.stop();
      _isSpeaking = false;
    }
  }

  @override
  void setRate(double rate) async {
    await _flutterTts.setSpeechRate(rate);
    _currentRate = rate;
  }
}