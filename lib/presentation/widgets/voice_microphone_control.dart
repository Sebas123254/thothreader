import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/voice_command_service_status.dart';
import '../providers/voice_command_providers.dart';

class VoiceMicrophoneControl extends ConsumerStatefulWidget {
  const VoiceMicrophoneControl({super.key});

  @override
  ConsumerState<VoiceMicrophoneControl> createState() =>
      _VoiceMicrophoneControlState();
}

class _VoiceMicrophoneControlState
    extends ConsumerState<VoiceMicrophoneControl> {
  String? _lastShownError;

  @override
  void initState() {
    super.initState();
    ref
        .read(voiceCommandServiceProvider)
        .errorMessage
        .addListener(_showRecognitionError);
    _showRecognitionError();
  }

  @override
  void dispose() {
    ref
        .read(voiceCommandServiceProvider)
        .errorMessage
        .removeListener(_showRecognitionError);
    super.dispose();
  }

  void _showRecognitionError() {
    final message = ref.read(voiceCommandServiceProvider).errorMessage.value;
    if (message == null) {
      _lastShownError = null;
      return;
    }
    if (message == _lastShownError) return;
    _lastShownError = message;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(voiceCommandServiceProvider);
    final dispatcher = ref.read(voiceDispatcherProvider);

    return ValueListenableBuilder<VoiceCommandServiceStatus>(
      valueListenable: service.status,
      builder: (context, status, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: status == VoiceCommandServiceStatus.listening
                ? 'Desactivar micrófono'
                : 'Activar micrófono',
            onPressed: () async {
              if (service.isActive) {
                await dispatcher.stop();
                return;
              }
              await dispatcher.start();
            },
            icon: Icon(service.isActive ? Icons.mic : Icons.mic_off),
          ),
          Text(switch (status) {
            VoiceCommandServiceStatus.off => 'Micrófono apagado',
            VoiceCommandServiceStatus.listening => 'Escuchando',
            VoiceCommandServiceStatus.permissionDenied => 'Sin permiso',
            VoiceCommandServiceStatus.error => 'Error de voz',
          }),
        ],
      ),
    );
  }
}
