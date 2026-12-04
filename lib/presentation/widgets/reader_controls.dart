import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thothreader/presentation/controllers/reader_controller.dart';

import 'voice_microphone_control.dart';

class ReaderControls extends ConsumerWidget {
  const ReaderControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(readerControllerProvider);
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
          itemBuilder: (context) => const [
            PopupMenuItem(value: 0.5, child: Text('0.5x')),
            PopupMenuItem(value: 0.75, child: Text('0.75x')),
            PopupMenuItem(value: 1.0, child: Text('1.0x')),
            PopupMenuItem(value: 1.25, child: Text('1.25x')),
            PopupMenuItem(value: 1.5, child: Text('1.5x')),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text('${state.speedRate}x'),
          ),
        ),
        const VoiceMicrophoneControl(),
      ],
    );
  }
}
