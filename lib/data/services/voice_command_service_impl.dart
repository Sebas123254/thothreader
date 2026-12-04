import '../../domain/models/voice_command.dart';
import '../../domain/services/voice_command_service.dart';

class VoiceCommandServiceImpl implements VoiceCommandService {
  @override
  Stream<VoiceCommand> listen() {
    return const Stream.empty();
  }
}
