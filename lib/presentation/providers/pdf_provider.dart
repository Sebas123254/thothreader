import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:thothreader/core/services/sentence_splitter.dart';
import 'package:thothreader/data/services/pdf_text_extractor.dart';
import 'package:thothreader/data/services/pdf_text_extractor_impl.dart';
import 'package:thothreader/domain/models/reading_session.dart';

final pdfExtractorProvider = Provider<PdfTextExtractor>(
  (ref) => PdfTextExtractorImpl(),
);

final readingSessionProvider =
    StateNotifierProvider<ReadingSessionNotifier, ReadingSession>((ref) {
      return ReadingSessionNotifier(ref);
    });

class ReadingSessionNotifier extends StateNotifier<ReadingSession> {
  final Ref _ref;

  ReadingSessionNotifier(this._ref)
    : super(
        ReadingSession(
          sentences: [],
          currentIndex: 0,
          status: ReadingStatus.idle,
          title: 'No Document',
        ),
      );

  Future<void> loadPdf(Uint8List bytes, String title) async {
    final extractor = _ref.read(pdfExtractorProvider);
    debugPrint('Extracting PDF text from ${bytes.length} bytes');
    final text = await extractor.extractText(bytes);
    debugPrint('Extracted PDF characters: ${text.length}');
    final sentences = SentenceSplitter.splitIntoSentences(text);
    debugPrint('PDF sentences: ${sentences.length}');

    state = ReadingSession(
      sentences: sentences,
      currentIndex: 0,
      status: ReadingStatus.idle,
      title: title,
    );
  }
}
