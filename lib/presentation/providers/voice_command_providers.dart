import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/voice_command_service_impl.dart';
import '../controllers/reader_controller.dart';
import '../controllers/voice_dispatcher.dart';

final voiceCommandServiceProvider = Provider<VoiceCommandServiceImpl>((ref) {
  final service = VoiceCommandServiceImpl();
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
});

final voiceDispatcherProvider = Provider<VoiceDispatcher>((ref) {
  final dispatcher = VoiceDispatcher(
    ref.watch(voiceCommandServiceProvider),
    ref.watch(readerControllerProvider.notifier),
  );
  ref.onDispose(() => unawaited(dispatcher.stop()));
  return dispatcher;
});
