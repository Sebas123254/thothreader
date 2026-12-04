import '../models/voice_command.dart';

abstract class VoiceCommandService {
  Stream<VoiceCommand> listen();

  Future<void> start();

  Future<void> stop();
}
