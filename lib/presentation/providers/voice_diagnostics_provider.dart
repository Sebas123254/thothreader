import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/reader_controller.dart';
import 'listen_mode_provider.dart';

class VoiceDiagnosticsNotifier extends StateNotifier<List<String>> {
  VoiceDiagnosticsNotifier() : super(const []);

  void record(
    String event, {
    required bool isTtsSpeaking,
    required ListenMode listenMode,
  }) {
    final now = DateTime.now();
    final time = [
      now.hour,
      now.minute,
      now.second,
    ].map((part) => part.toString().padLeft(2, '0')).join(':');
    final speaking = isTtsSpeaking ? 'sí' : 'no';
    final mode = listenMode == ListenMode.headphones ? 'audífonos' : 'altavoz';
    final line = '$time | $event | TTS hablando: $speaking | escucha: $mode';

    final lines = [...state, line];
    if (lines.length > 20) lines.removeRange(0, lines.length - 20);
    state = List.unmodifiable(lines);
    debugPrint(line);
  }
}

final voiceDiagnosticsProvider =
    StateNotifierProvider<VoiceDiagnosticsNotifier, List<String>>(
      (ref) => VoiceDiagnosticsNotifier(),
    );

final voiceDiagnosticLoggerProvider = Provider<void Function(String)>((ref) {
  return (event) {
    final readerState = ref.read(readerControllerProvider);
    ref
        .read(voiceDiagnosticsProvider.notifier)
        .record(
          event,
          isTtsSpeaking: readerState.playerState == PlayerState.playing,
          listenMode: ref.read(listenModeProvider),
        );
  };
});
