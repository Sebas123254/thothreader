import '../models/sentence.dart';

abstract class PdfTextExtractor {
  Future<List<Sentence>> extract(String path);
}
