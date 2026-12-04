import 'dart:async';

import 'package:thothreader/core/services/tts_service.dart';

/// A mock implementation of TtsService for testing purposes.
class MockTtsService implements TtsService {
  // Use a list to track calls for assertions in tests
  final List<String> spokenTexts = [];
  final List<double> setRates = [];
  final List<bool> stoppedCalls = [];

  // Mock stream controllers to control test flow
  final StreamController<void> _onCompleteController = StreamController<void>();
  final StreamController<Map<int, int>> _onProgressController = StreamController<Map<int, int>>();

  // Public accessors for testing
  @override
  Stream<void> get onComplete => _onCompleteController.stream;
  @override
  Stream<Map<int, int>> get onProgress => _onProgressController.stream;

  @override
  void speak(String text) {
    spokenTexts.add(text);
    // In a real test, we might trigger the completion handler later
  }

  @override
  void stop() {
    stoppedCalls.add(true);
  }

  @override
  void setRate(double rate) {
    setRates.add(rate);
  }

  // Helper methods for tests to manually trigger stream events
  void triggerComplete() {
    _onCompleteController.add(null);
  }

  void triggerProgress(Map<int, int> offsets) {
    _onProgressController.add(offsets);
  }
}