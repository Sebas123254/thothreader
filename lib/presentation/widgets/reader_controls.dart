import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thothreader/presentation/controllers/reader_controller.dart';
import 'package:thothreader/presentation/providers/listen_mode_provider.dart';

import 'voice_microphone_control.dart';

class ReaderControls extends ConsumerWidget {
  const ReaderControls({super.key, this.onMicrophoneLongPress});

  final VoidCallback? onMicrophoneLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(readerControllerProvider);
    final listenMode = ref.watch(listenModeProvider);
    final controller = ref.read(readerControllerProvider.notifier);
    final playIcon = switch (state.playerState) {
      PlayerState.playing => Icons.pause,
      PlayerState.paused || PlayerState.stopped => Icons.play_arrow,
    };

    return Wrap(
      alignment: WrapAlignment.spaceEvenly,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        IconButton(
          tooltip: 'Anterior',
          onPressed: () => controller.previous(),
          icon: const Icon(Icons.skip_previous),
        ),
        IconButton(
          tooltip: 'Repetir',
          onPressed: () => controller.repeat(),
          icon: const Icon(Icons.replay),
        ),
        IconButton(
          tooltip: state.playerState == PlayerState.playing
              ? 'Pausar'
              : 'Reproducir',
          onPressed: () {
            switch (state.playerState) {
              case PlayerState.playing:
                unawaited(controller.pause());
                break;
              case PlayerState.paused:
                unawaited(controller.resume());
                break;
              case PlayerState.stopped:
                unawaited(controller.playOrResume());
                break;
            }
          },
          icon: Icon(playIcon),
        ),
        IconButton(
          tooltip: 'Siguiente',
          onPressed: () => controller.next(),
          icon: const Icon(Icons.skip_next),
        ),
        PopupMenuButton<double>(
          tooltip: 'Velocidad de lectura',
          initialValue: state.speedRate,
          onSelected: (rate) => controller.setRate(rate),
          itemBuilder: (context) => [
            for (final rate in readingSpeedRates)
              PopupMenuItem(value: rate, child: Text('${rate}x')),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text('${state.speedRate}x'),
          ),
        ),
        IconButton(
          tooltip: listenMode == ListenMode.headphones
              ? 'Cambiar a altavoz'
              : 'Cambiar a audífonos',
          onPressed: () {
            ref
                .read(listenModeProvider.notifier)
                .state = listenMode == ListenMode.headphones
                ? ListenMode.speaker
                : ListenMode.headphones;
          },
          icon: Icon(
            listenMode == ListenMode.headphones
                ? Icons.headphones
                : Icons.volume_up,
          ),
        ),
        VoiceMicrophoneControl(onLongPress: onMicrophoneLongPress),
      ],
    );
  }
}
