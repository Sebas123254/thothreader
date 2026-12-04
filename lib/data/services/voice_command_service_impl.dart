import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../domain/models/voice_command.dart';
import '../../domain/models/voice_command_service_status.dart';
import '../../domain/services/voice_command_service.dart';
import '../../core/services/voice_command_result_handler.dart';
import 'speech_recognition_client.dart';
import 'speech_error_message.dart';
import 'voice_command_restart_scheduler.dart';

class VoiceCommandServiceImpl implements VoiceCommandService {
  VoiceCommandServiceImpl({SpeechToText? speech})
    : _recognizer = SpeechRecognitionClient(speech ?? SpeechToText());

  final SpeechRecognitionClient _recognizer;
  final StreamController<VoiceCommand> _commands =
      StreamController<VoiceCommand>.broadcast();
  final ValueNotifier<VoiceCommandServiceStatus> status = ValueNotifier(
    VoiceCommandServiceStatus.off,
  );
  final ValueNotifier<String?> errorMessage = ValueNotifier(null);
  final VoiceCommandRestartScheduler _restartScheduler =
      VoiceCommandRestartScheduler();
  final VoiceCommandResultHandler _resultHandler = VoiceCommandResultHandler();
  bool _initialized = false;
  bool _active = false;
  bool _starting = false;
  bool _restartingForCommand = false;
  String? _lastReportedErrorMsg;

  bool get isActive => _active;

  @override
  Stream<VoiceCommand> listen() => _commands.stream;

  @override
  Future<void> start() async {
    if (_active || _starting) return;
    _starting = true;
    _lastReportedErrorMsg = null;
    errorMessage.value = null;
    try {
      if (!_initialized) {
        final available = await _recognizer.initialize(
          onStatus: _onStatus,
          onError: _onError,
        );
        if (!available) {
          final hasPermission = await _recognizer.hasPermission;
          status.value = hasPermission
              ? VoiceCommandServiceStatus.error
              : VoiceCommandServiceStatus.permissionDenied;
          _reportError(
            _recognizer.lastErrorMsg ??
                (hasPermission
                    ? 'error_speech_recognizer_disabled'
                    : 'error_permission'),
          );
          return;
        }
        _initialized = true;
      }

      _active = true;
      await _beginListening();
    } on Exception catch (error) {
      status.value = VoiceCommandServiceStatus.error;
      _reportError(error.toString());
    } finally {
      _starting = false;
    }
  }

  Future<void> _beginListening() async {
    if (!_active || _recognizer.isListening) return;
    _resultHandler.resetSession();
    _restartingForCommand = false;
    try {
      await _recognizer.listen(_onResult);
      status.value = VoiceCommandServiceStatus.listening;
    } on Exception catch (error) {
      status.value = VoiceCommandServiceStatus.error;
      _reportError(error.toString());
      _scheduleRestart(failed: true);
    }
  }

  void _onResult(SpeechRecognitionResult result) {
    final command = _resultHandler.process(
      result.recognizedWords,
      isFinal: result.finalResult,
    );
    if (command == null || _restartingForCommand) return;
    _restartScheduler.reset();
    _commands.add(command);
    unawaited(_restartAfterCommand());
  }

  Future<void> _restartAfterCommand() async {
    if (!_active || _restartingForCommand) return;
    _restartingForCommand = true;
    _restartScheduler.cancel();
    try {
      if (_recognizer.isListening) await _recognizer.stop();
    } on Exception catch (error) {
      debugPrint('No se pudo detener la sesión de voz: $error');
    }
    if (_active) _scheduleRestart();
  }

  void _onStatus(String speechStatus) {
    if (_active &&
        !_restartingForCommand &&
        (speechStatus == 'done' || speechStatus == 'notListening')) {
      _scheduleRestart();
    }
  }

  void _onError(SpeechRecognitionError error) {
    final permissionDenied = error.errorMsg.contains('permission');
    if (permissionDenied || error.permanent) {
      _active = false;
      _restartScheduler.cancel();
      status.value = permissionDenied
          ? VoiceCommandServiceStatus.permissionDenied
          : VoiceCommandServiceStatus.error;
      _reportError(error.errorMsg);
    } else if (_active) {
      debugPrint('Error de reconocimiento de voz: ${error.errorMsg}');
      status.value = VoiceCommandServiceStatus.error;
      _scheduleRestart(failed: true);
    }
  }

  void _reportError(String errorMsg) {
    if (_lastReportedErrorMsg == errorMsg) return;
    _lastReportedErrorMsg = errorMsg;
    debugPrint('Error de reconocimiento de voz: $errorMsg');
    errorMessage.value = translateSpeechError(errorMsg);
  }

  void _scheduleRestart({bool failed = false}) {
    if (!_active) return;
    _restartScheduler.schedule(
      failed: failed,
      restart: () => unawaited(
        _beginListening().catchError((Object error) {
          debugPrint('Falló el reinicio del reconocimiento de voz: $error');
        }),
      ),
    );
  }

  @override
  Future<void> stop() async {
    _active = false;
    _restartScheduler.cancel();
    if (_recognizer.isListening) await _recognizer.stop();
    status.value = VoiceCommandServiceStatus.off;
  }

  Future<void> dispose() async {
    await stop();
    await _commands.close();
    status.dispose();
    errorMessage.dispose();
  }
}
