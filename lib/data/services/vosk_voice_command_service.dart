import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/models/voice_command_service_status.dart';
import '../../domain/services/voice_command_service.dart';
import 'vosk_recognizer_client.dart';
import 'vosk_text_and_grammar.dart';

class VoskVoiceCommandService implements StatefulVoiceCommandService {
  VoskVoiceCommandService({
    required this._client,
    this._diagnosticLogger,
  });

  static const String missingModelMessage =
      'Falta el modelo de voz. Revisa assets/models/README.md';

  final VoskRecognizerClient _client;
  final void Function(String event)? _diagnosticLogger;
  final StreamController<VoiceRecognitionResult> _results =
      StreamController<VoiceRecognitionResult>.broadcast();
  @override
  final ValueNotifier<VoiceCommandServiceStatus> status = ValueNotifier(
    VoiceCommandServiceStatus.off,
  );
  @override
  final ValueNotifier<String?> errorMessage = ValueNotifier(null);

  StreamSubscription<String>? _partialSub;
  StreamSubscription<String>? _resultSub;
  bool _active = false;
  bool _starting = false;

  @override
  bool get isActive => _active;

  @override
  Stream<VoiceRecognitionResult> listen() => _results.stream;

  @override
  Future<void> start() async {
    if (_active || _starting) return;
    _starting = true;
    errorMessage.value = null;
    try {
      final stopwatch = Stopwatch()..start();
      await _client.ensureInitialized(buildVoskGrammar());
      stopwatch.stop();
      _log('Vosk listo en ${stopwatch.elapsedMilliseconds} ms');
      _attachStreams();
      await _client.start(onError: _onRecognitionError);
      _active = true;
      status.value = VoiceCommandServiceStatus.listening;
      _log('Vosk escucha iniciada');
    } on VoskModelLoadException catch (error) {
      _handleError(missingModelMessage, error);
    } catch (error) {
      final denied = error.toString().toLowerCase().contains('permission');
      status.value = denied
          ? VoiceCommandServiceStatus.permissionDenied
          : VoiceCommandServiceStatus.error;
      errorMessage.value = denied ? 'Permiso de micrófono denegado.' : '$error';
      _log('Vosk error al iniciar: $error');
    } finally {
      _starting = false;
    }
  }

  void _attachStreams() {
    _partialSub ??= _client.onPartial.listen(
      (payload) => _handlePayload(payload, isFinal: false),
    );
    _resultSub ??= _client.onResult.listen(
      (payload) => _handlePayload(payload, isFinal: true),
    );
  }

  void _handlePayload(String payload, {required bool isFinal}) {
    if (!_active) return;
    final text = extractVoskText(payload, isFinal: isFinal);
    final label = isFinal ? 'final' : 'parcial';
    if (text == null) {
      _log('Vosk descartado ($label): vacío o [unk]');
      return;
    }
    _log('Vosk $label: "$text"');
    _results.add((text: text, isFinal: isFinal));
  }

  void _onRecognitionError(Object error) {
    _active = false;
    status.value = VoiceCommandServiceStatus.error;
    errorMessage.value = '$error';
    _log('Vosk error de reconocimiento: $error');
  }

  void _handleError(String userMessage, Object error) {
    _active = false;
    status.value = VoiceCommandServiceStatus.error;
    errorMessage.value = userMessage;
    _log('Vosk error: $error');
  }

  @override
  Future<void> restartAfterCommand() async {
    if (!_active) return;
    await _client.reset();
    _log('Vosk reconocedor reiniciado tras comando');
  }

  @override
  Future<void> stop() async {
    final wasActive = _active;
    _active = false;
    await _client.stop();
    status.value = VoiceCommandServiceStatus.off;
    if (wasActive) _log('Vosk escucha detenida');
  }

  @override
  Future<void> dispose() async {
    await stop();
    await _partialSub?.cancel();
    await _resultSub?.cancel();
    await _client.dispose();
    await _results.close();
    status.dispose();
    errorMessage.dispose();
  }

  void _log(String event) {
    debugPrint(event);
    _diagnosticLogger?.call(event);
  }
}
