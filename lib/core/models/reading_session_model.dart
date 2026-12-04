import 'package:thothreader/core/models/sentence_model.dart';

class ReadingSession {
  final String title;
  final List<Sentence> sentences;

  ReadingSession({required this.title, required this.sentences});
}