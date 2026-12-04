import 'dart:convert';

import '../../core/services/voice_command_parser.dart';

const String voskUnknownToken = '[unk]';

List<String> buildVoskGrammar([Iterable<String>? phrases]) {
  final source = phrases ?? VoiceCommandParser.vocabularyPhrases;
  final grammar = <String>{};
  for (final phrase in source) {
    final trimmed = phrase.trim().toLowerCase();
    if (trimmed.isNotEmpty) grammar.add(trimmed);
    final normalized = VoiceCommandParser.normalize(phrase);
    if (normalized.isNotEmpty) grammar.add(normalized);
  }
  grammar.add(voskUnknownToken);
  return List.unmodifiable(grammar);
}

String? extractVoskText(String jsonPayload, {required bool isFinal}) {
  final Object? decoded;
  try {
    decoded = jsonDecode(jsonPayload);
  } on FormatException {
    return null;
  }
  if (decoded is! Map<String, dynamic>) return null;
  final raw = decoded[isFinal ? 'text' : 'partial'];
  if (raw is! String) return null;

  final tokens = raw
      .trim()
      .split(RegExp(r'\s+'))
      .where((token) => token.isNotEmpty && token != voskUnknownToken)
      .toList(growable: false);
  if (tokens.isEmpty) return null;
  return tokens.join(' ');
}
