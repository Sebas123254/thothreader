import 'dart:async';

import '../../domain/models/voice_command.dart';
import '../../domain/services/voice_command_service.dart';
import 'reader_controller.dart';

class VoiceDispatcher {
  VoiceDispatcher(this._service, this._readerController);

  final VoiceCommandService _service;
  final ReaderController _readerController;
  StreamSubscription<VoiceCommand>? _subscription;

  Future<void> start() async {
    _subscription ??= _service.listen().listen(_dispatch);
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
    await _service.stop();
  }

  void _dispatch(VoiceCommand command) {
    switch (command) {
      case VoiceCommand.pause:
        unawaited(_readerController.pause());
      case VoiceCommand.resume:
        unawaited(_readerController.resume());
      case VoiceCommand.repeat:
        unawaited(_readerController.repeat());
      case VoiceCommand.previous:
        unawaited(_readerController.previous());
      case VoiceCommand.next:
        unawaited(_readerController.next());
    }
  }
}
