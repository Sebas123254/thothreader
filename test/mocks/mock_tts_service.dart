import 'dart:async';

import 'package:thothreader/core/services/tts_service.dart';

class MockTtsService implements TtsService {
  final List<String> spokenTexts = [];
  final List<double> setRates = [];
  final List<double> setVolumes = [];
  final List<bool> stoppedCalls = [];
  final StreamController<void> _onCompleteController = StreamController<void>();
  final StreamController<Map<int, int>> _onProgressController =
      StreamController<Map<int, int>>();

  @override
  Stream<void> get onComplete => _onCompleteController.stream;

  @override
  Stream<Map<int, int>> get onProgress => _onProgressController.stream;

  @override
  Future<void> speak(String text) async {
    spokenTexts.add(text);
  }

  @override
  Future<void> stop() async {
    stoppedCalls.add(true);
  }

  @override
  Future<void> setRate(double rate) async {
    setRates.add(rate);
  }

  @override
  Future<void> setVolume(double volume) async {
    setVolumes.add(volume);
  }

  void triggerComplete() {
    _onCompleteController.add(null);
  }

  void triggerProgress(Map<int, int> offsets) {
    _onProgressController.add(offsets);
  }

  Future<void> dispose() async {
    await _onCompleteController.close();
    await _onProgressController.close();
  }
}
