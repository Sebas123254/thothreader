import 'package:flutter/foundation.dart';
import 'package:vosk_flutter_service/vosk_flutter_service.dart';

import '../../core/constants.dart';
import 'vosk_recognizer_client.dart';

class PluginVoskRecognizerClient implements VoskRecognizerClient {
  static const int _sampleRate = 16000;
  static Model? _cachedModel;

  VoskFlutterPlugin? _vosk;
  Recognizer? _recognizer;
  SpeechService? _speechService;

  VoskFlutterPlugin get _plugin => _vosk ??= VoskFlutterPlugin.instance();

  @override
  Stream<String> get onPartial => _speechService!.onPartial();

  @override
  Stream<String> get onResult => _speechService!.onResult();

  @override
  Future<void> ensureInitialized(List<String> grammar) async {
    if (_speechService != null) return;
    final model = await _loadModelOnce();
    try {
      _recognizer ??= await _plugin.createRecognizer(
        model: model,
        sampleRate: _sampleRate,
        grammar: grammar,
      );
    } catch (error) {
      debugPrint('Vosk createRecognizer error: $error');
      rethrow;
    }
    _speechService = await _plugin.initSpeechService(_recognizer!);
  }

  Future<Model> _loadModelOnce() async {
    if (_cachedModel != null) return _cachedModel!;
    final stopwatch = Stopwatch()..start();
    try {
      final modelPath = await ModelLoader().loadFromAssets(
        AppConstants.voskModelAssetPath,
      );
      final model = await _plugin.createModel(modelPath);
      stopwatch.stop();
      debugPrint('Vosk modelo cargado en ${stopwatch.elapsedMilliseconds} ms');
      _cachedModel = model;
      return model;
    } catch (error) {
      stopwatch.stop();
      throw VoskModelLoadException(error);
    }
  }

  @override
  Future<void> start({void Function(Object error)? onError}) async {
    await _speechService?.start(onRecognitionError: onError);
  }

  @override
  Future<void> stop() async {
    await _speechService?.stop();
  }

  @override
  Future<void> reset() async {
    await _speechService?.reset();
  }

  @override
  Future<void> dispose() async {
    await _speechService?.dispose();
    _speechService = null;
    await _recognizer?.dispose();
    _recognizer = null;
  }
}
