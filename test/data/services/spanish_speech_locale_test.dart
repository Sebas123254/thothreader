import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/data/services/spanish_speech_locale.dart';

void main() {
  group('chooseSpanishSpeechLocale', () {
    test('uses es-MX without validation for an empty locale list', () {
      final choice = chooseSpanishSpeechLocale(
        availableLocaleIds: [],
        systemLocaleId: 'en-US',
        isWeb: false,
      );

      expect(choice.localeId, 'es-MX');
      expect(choice.unvalidated, isTrue);
      expect(choice.usedSystemLocale, isFalse);
    });

    test('prefers es_MX and preserves the package locale format', () {
      final choice = chooseSpanishSpeechLocale(
        availableLocaleIds: ['es-ES', 'es_MX'],
        systemLocaleId: 'en-US',
        isWeb: false,
      );

      expect(choice.localeId, 'es_MX');
      expect(choice.unvalidated, isFalse);
    });

    test('uses es_ES when it is the only Spanish locale', () {
      final choice = chooseSpanishSpeechLocale(
        availableLocaleIds: ['es-ES'],
        systemLocaleId: 'en-US',
        isWeb: false,
      );

      expect(choice.localeId, 'es-ES');
      expect(choice.usedSystemLocale, isFalse);
    });

    test('falls back to the system locale when Spanish is unavailable', () {
      final choice = chooseSpanishSpeechLocale(
        availableLocaleIds: ['en-US', 'fr-FR'],
        systemLocaleId: 'en-US',
        isWeb: false,
      );

      expect(choice.localeId, 'en-US');
      expect(choice.usedSystemLocale, isTrue);
      expect(choice.unvalidated, isFalse);
    });

    test('uses unvalidated es-MX on web even with returned locales', () {
      final choice = chooseSpanishSpeechLocale(
        availableLocaleIds: ['en-US'],
        systemLocaleId: 'en-US',
        isWeb: true,
      );

      expect(choice.localeId, 'es-MX');
      expect(choice.unvalidated, isTrue);
    });
  });
}
