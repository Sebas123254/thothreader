import '../../domain/services/voice_command_service.dart';
import 'vosk_recognizer_client_io.dart';
import 'vosk_voice_command_service.dart';

StatefulVoiceCommandService? createVoskServiceIfAvailable({
  void Function(String event)? diagnosticLogger,
}) => VoskVoiceCommandService(
  client: PluginVoskRecognizerClient(),
  diagnosticLogger: diagnosticLogger,
);
