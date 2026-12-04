import 'sentence.dart';
import 'package:uuid/uuid.dart';

enum ReadingStatus { idle, reading, paused, finished }

class ReadingSession {
  final String id;
  final List<Sentence> sentences;
  final int currentIndex;
  final ReadingStatus status;
  final String title;

  ReadingSession({
    String? id,
    required this.sentences,
    required this.currentIndex,
    required this.status,
    required this.title,
  }) : id = id ?? const Uuid().v4();

  ReadingSession copyWith({
    List<Sentence>? sentences,
    int? currentIndex,
    ReadingStatus? status,
    String? title,
  }) {
    return ReadingSession(
      id: id,
      sentences: sentences ?? this.sentences,
      currentIndex: currentIndex ?? this.currentIndex,
      status: status ?? this.status,
      title: title ?? this.title,
    );
  }
}
