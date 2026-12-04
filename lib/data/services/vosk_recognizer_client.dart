class VoskModelLoadException implements Exception {
  VoskModelLoadException(this.cause);

  final Object cause;

  @override
  String toString() => 'VoskModelLoadException: $cause';
}

abstract class VoskRecognizerClient {
  Future<void> ensureInitialized(List<String> grammar);

  Stream<String> get onPartial;

  Stream<String> get onResult;

  Future<void> start({void Function(Object error)? onError});

  Future<void> stop();

  Future<void> reset();

  Future<void> dispose();
}
