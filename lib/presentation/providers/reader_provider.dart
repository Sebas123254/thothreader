import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/reading_session.dart';

final readerProvider = StateNotifierProvider<ReaderNotifier, ReadingSession>((ref) {
  return ReaderNotifier();
});

class ReaderNotifier extends StateNotifier<ReadingSession> {
  ReaderNotifier() : super(ReadingSession(
    sentences: [],
    currentIndex: 0,
    status: ReadingStatus.idle,
    title: 'No Document',
  ));

  void updateStatus(ReadingStatus status) {
    state = state.copyWith(status: status);
  }
}
