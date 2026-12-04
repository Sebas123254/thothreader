import 'package:flutter/foundation.dart';

import '../models/voice_command_service_status.dart';

typedef VoiceRecognitionResult = ({String text, bool isFinal});

abstract class VoiceCommandService {
  Stream<VoiceRecognitionResult> listen();

  Future<void> start();

  Future<void> stop();

  Future<void> restartAfterCommand();
}

abstract class StatefulVoiceCommandService implements VoiceCommandService {
  ValueListenable<VoiceCommandServiceStatus> get status;

  ValueListenable<String?> get errorMessage;

  bool get isActive;

  Future<void> dispose();
}
