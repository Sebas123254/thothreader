import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../data/services/voice_command_service_impl.dart';
import '../../data/services/vosk_service.dart';
import '../../domain/services/voice_command_service.dart';
import '../controllers/reader_controller.dart';
import '../controllers/voice_dispatcher.dart';
import 'voice_service_platform.dart';
import 'voice_diagnostics_provider.dart';
import 'listen_mode_provider.dart';

final voiceCommandServiceProvider = Provider<StatefulVoiceCommandService>((
  ref,
) {
  final logger = ref.read(voiceDiagnosticLoggerProvider);
  final useVosk = shouldUseVosk(
    platform: defaultTargetPlatform,
    isWeb: kIsWeb,
    useVoskOnAndroid: AppConstants.useVoskOnAndroid,
  );
  final service =
      (useVosk
          ? createVoskServiceIfAvailable(diagnosticLogger: logger)
          : null) ??
      VoiceCommandServiceImpl(diagnosticLogger: logger);
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
});

final voiceDispatcherProvider = Provider<VoiceDispatcher>((ref) {
  final dispatcher = VoiceDispatcher(
    ref.watch(voiceCommandServiceProvider),
    ref.watch(readerControllerProvider.notifier),
    ref.watch(ttsServiceProvider),
    () => ref.read(listenModeProvider),
    diagnosticLogger: ref.read(voiceDiagnosticLoggerProvider),
  );
  ref.listen<ListenMode>(listenModeProvider, (_, mode) {
    dispatcher.onListenModeChanged(mode);
  });
  ref.onDispose(() => unawaited(dispatcher.stop()));
  return dispatcher;
});
