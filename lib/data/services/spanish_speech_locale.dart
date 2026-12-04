typedef SpanishSpeechLocaleChoice = ({
  String? localeId,
  bool usedSystemLocale,
  bool unvalidated,
});

SpanishSpeechLocaleChoice chooseSpanishSpeechLocale({
  required List<String> availableLocaleIds,
  required String? systemLocaleId,
  required bool isWeb,
}) {
  if (isWeb || availableLocaleIds.isEmpty) {
    return (localeId: 'es-MX', usedSystemLocale: false, unvalidated: true);
  }

  String normalize(String localeId) =>
      localeId.replaceAll('-', '_').toLowerCase();
  for (final preferred in ['es_mx', 'es_es']) {
    for (final localeId in availableLocaleIds) {
      if (normalize(localeId) == preferred) {
        return (
          localeId: localeId,
          usedSystemLocale: false,
          unvalidated: false,
        );
      }
    }
  }
  for (final localeId in availableLocaleIds) {
    if (normalize(localeId).startsWith('es')) {
      return (localeId: localeId, usedSystemLocale: false, unvalidated: false);
    }
  }
  return (localeId: systemLocaleId, usedSystemLocale: true, unvalidated: false);
}
