import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'spanish_speech_locale.dart';

class SpeechRecognitionClient {
  SpeechRecognitionClient(this._speech);

  final SpeechToText _speech;
  String? _localeId;

  bool get isListening => _speech.isListening;
  Future<bool> get hasPermission => _speech.hasPermission;
  String? get lastErrorMsg => _speech.lastError?.errorMsg;

  Future<bool> initialize({
    required SpeechStatusListener onStatus,
    required SpeechErrorListener onError,
  }) async {
    final available = await _speech.initialize(
      onStatus: onStatus,
      onError: onError,
    );
    if (!available) return false;

    final locales = kIsWeb ? <LocaleName>[] : await _speech.locales();
    final usesUncheckedLocale = kIsWeb || locales.isEmpty;
    final systemLocale = usesUncheckedLocale
        ? null
        : await _speech.systemLocale();
    final choice = chooseSpanishSpeechLocale(
      availableLocaleIds: locales.map((locale) => locale.localeId).toList(),
      systemLocaleId: systemLocale?.localeId,
      isWeb: kIsWeb,
    );
    _localeId = choice.localeId;
    if (choice.unvalidated) {
      debugPrint('Usando es-MX sin validar el locale disponible.');
    } else if (choice.usedSystemLocale) {
      debugPrint(
        'No hay locale español; usando el locale del sistema '
        '${choice.localeId ?? '(predeterminado del sistema)'}.',
      );
    }
    return available;
  }

  Future<void> listen(SpeechResultListener onResult) => _speech.listen(
    onResult: onResult,
    listenOptions: SpeechListenOptions(
      localeId: _localeId,
      partialResults: true,
      cancelOnError: true,
    ),
  );

  Future<void> stop() => _speech.stop();
}
