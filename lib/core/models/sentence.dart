class Sentence {
  final String id;
  final String text;
  final int startOffset;
  final int endOffset;

  Sentence({
    required this.id,
    required this.text,
    required this.startOffset,
    required this.endOffset,
  });

  factory Sentence.fromMap(Map<String, dynamic> map) {
    return Sentence(
      id: map['id'] as String,
      text: map['text'] as String,
      startOffset: map['startOffset'] as int,
      endOffset: map['endOffset'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'startOffset': startOffset,
      'endOffset': endOffset,
    };
  }
}
