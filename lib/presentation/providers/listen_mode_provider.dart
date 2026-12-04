import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ListenMode { headphones, speaker }

final listenModeProvider = StateProvider<ListenMode>(
  (ref) => ListenMode.headphones,
);
