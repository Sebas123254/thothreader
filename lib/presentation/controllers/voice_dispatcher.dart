import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/services/echo_filter.dart';
import '../../core/services/tts_service.dart';
import '../../core/services/voice_command_parser.dart';
import '../../core/services/voice_command_result_handler.dart';
import '../../domain/models/voice_command.dart';
import '../../domain/services/voice_command_service.dart';
import '../providers/listen_mode_provider.dart';
import 'reader_controller.dart';

class VoiceDispatcher {
  VoiceDispatcher(
    this._service,
    this._readerController,
    this._ttsService,
    this._listenMode, {
    this._diagnosticLogger,
  });

  final VoiceCommandService _service;
  final ReaderController _readerController;
  final TtsService _ttsService;
  final ListenMode Function() _listenMode;
  final void Function(String event)? _diagnosticLogger;
  final VoiceCommandResultHandler _resultHandler = VoiceCommandResultHandler();
  StreamSubscription<VoiceRecognitionResult>? _subscription;
  Timer? _restoreTimer;
  bool _isDucked = false;

  Future<void> start() async {
    _subscription ??= _service.listen().listen(_handleResult);
    try {
      await _service.start();
    } catch (_) {
      await _subscription?.cancel();
      _subscription = null;
      rethrow;
    }
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    _restoreVolume();
    await _service.stop();
  }

  void onListenModeChanged(ListenMode mode) {
    if (mode == ListenMode.headphones) _restoreVolume();
  }

  void _handleResult(VoiceRecognitionResult result) {
    _logDiagnostic(
      'Texto reconocido (${result.isFinal ? 'final' : 'parcial'}): "${result.text}"',
    );
    final speakerMode = _listenMode() == ListenMode.speaker;
    final readerState = _readerController.currentState;
    final session = readerState.session;
    final sentence =
        session != null && readerState.currentIndex < session.sentences.length
        ? session.sentences[readerState.currentIndex].text
        : null;
    final range = _currentWordRange(readerState.currentWordOffsets);
    if (speakerMode &&
        sentence != null &&
        isEcho(result.text, sentence, range)) {
      _resultHandler.resetStrictPartial();
      _logDiagnostic('Comando descartado: motivo=eco; texto="${result.text}"');
      return;
    }
    final detectedCommand = VoiceCommandParser.parse(result.text);
    if (speakerMode &&
        !result.isFinal &&
        detectedCommand != null &&
        VoiceCommandParser.containsHighRiskWord(result.text)) {
      _resultHandler.resetStrictPartial();
      _logDiagnostic(
        'Comando descartado: motivo=palabra de alto riesgo; texto="${result.text}"',
      );
      return;
    }

    final isSpeaking = readerState.playerState == PlayerState.playing;
    if (speakerMode && isSpeaking && !result.isFinal) _duckVolume();
    final command = _resultHandler.process(
      result.text,
      isFinal: result.isFinal,
      strictMode: speakerMode && isSpeaking,
      onDiscarded: (reason) => _logDiagnostic(
        'Comando descartado: motivo=$reason; texto="${result.text}"',
      ),
    );
    if (command == null) return;
    _logDiagnostic('Comando detectado: ${command.name}');
    _restoreVolume();
    _dispatch(command);
    unawaited(_service.restartAfterCommand());
  }

  ({int start, int end})? _currentWordRange(Map<int, int> offsets) {
    if (offsets.isEmpty) return null;
    final word = offsets.entries.first;
    return (start: word.key, end: word.value);
  }

  void _duckVolume() {
    _restoreTimer?.cancel();
    if (!_isDucked) {
      _isDucked = true;
      unawaited(_setVolume(0.3));
    }
    _restoreTimer = Timer(const Duration(seconds: 2), _restoreVolume);
  }

  void _restoreVolume() {
    _restoreTimer?.cancel();
    _restoreTimer = null;
    if (!_isDucked) return;
    _isDucked = false;
    unawaited(_setVolume(1.0));
  }

  Future<void> _setVolume(double volume) async {
    try {
      await _ttsService.setVolume(volume);
    } catch (error) {
      debugPrint('No se pudo ajustar el volumen TTS: $error');
    }
  }

  void _logDiagnostic(String event) => _diagnosticLogger?.call(event);

  void _dispatch(VoiceCommand command) {
    switch (command) {
      case VoiceCommand.pause:
        unawaited(_readerController.pause());
      case VoiceCommand.resume:
        unawaited(_readerController.resume());
      case VoiceCommand.slower:
        unawaited(_readerController.slower());
      case VoiceCommand.faster:
        unawaited(_readerController.faster());
      case VoiceCommand.repeat:
        unawaited(_readerController.repeat());
      case VoiceCommand.previous:
        unawaited(_readerController.previous());
      case VoiceCommand.next:
        unawaited(_readerController.next());
    }
  }
}
