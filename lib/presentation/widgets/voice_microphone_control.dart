import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../domain/models/voice_command_service_status.dart';
import '../../domain/services/voice_command_service.dart';
import '../providers/voice_command_providers.dart';

class VoiceMicrophoneControl extends ConsumerStatefulWidget {
  const VoiceMicrophoneControl({super.key, this.onLongPress});

  final VoidCallback? onLongPress;

  @override
  ConsumerState<VoiceMicrophoneControl> createState() =>
      _VoiceMicrophoneControlState();
}

class _VoiceMicrophoneControlState
    extends ConsumerState<VoiceMicrophoneControl> {
  late final StatefulVoiceCommandService _service;
  String? _lastShownError;

  @override
  void initState() {
    super.initState();
    _service = ref.read(voiceCommandServiceProvider);
    _service.errorMessage.addListener(_showRecognitionError);
    _showRecognitionError();
  }

  @override
  void dispose() {
    _service.errorMessage.removeListener(_showRecognitionError);
    super.dispose();
  }

  void _showRecognitionError() {
    final message = _service.errorMessage.value;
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

    return ValueListenableBuilder<VoiceCommandServiceStatus>(
      valueListenable: service.status,
      builder: (context, status, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: status == VoiceCommandServiceStatus.listening
                  ? 'Desactivar micrófono'
                  : 'Activar micrófono',
              onPressed: () => _toggleMicrophone(service),
              onLongPress: kDebugMode ? widget.onLongPress : null,
              icon: Icon(service.isActive ? Icons.mic : Icons.mic_off),
            ),
            Text(switch (status) {
              VoiceCommandServiceStatus.off => 'Micrófono apagado',
              VoiceCommandServiceStatus.listening => 'Escuchando',
              VoiceCommandServiceStatus.permissionDenied => 'Sin permiso',
              VoiceCommandServiceStatus.error => 'Error de voz',
            }),
          ],
        );
      },
    );
  }

  Future<void> _toggleMicrophone(StatefulVoiceCommandService service) async {
    if (service.isActive) {
      await ref.read(voiceDispatcherProvider).stop();
      return;
    }
    if (!await _requestMicrophonePermission()) return;
    await ref.read(voiceDispatcherProvider).start();
  }

  Future<bool> _requestMicrophonePermission() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return true;
    }

    final permission = await Permission.microphone.request();
    if (permission.isGranted) return true;
    if (permission.isPermanentlyDenied && mounted) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Permiso del micrófono'),
          content: const Text(
            'Activa el permiso del micrófono en los ajustes para usar '
            'los comandos de voz.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                final opened = await openAppSettings();
                if (!opened && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No se pudieron abrir los ajustes.'),
                    ),
                  );
                }
              },
              child: const Text('Abrir ajustes'),
            ),
          ],
        ),
      );
      return false;
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Se necesita el permiso del micrófono.')),
      );
    }
    return false;
  }
}
