import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/core/services/text_cleaner.dart';

void main() {
  group('TextCleaner', () {
    test('joins words split by a line-ending hyphen', () {
      expect(TextCleaner.cleanText('investi-\ngación'), 'investigación');
    });

    test('removes a header repeated across most pages', () {
      final text = TextCleaner.cleanText(
        'ENCABEZADO\n1\nPrimera página\f'
        'ENCABEZADO\n2\nSegunda página\f'
        'ENCABEZADO\n3\nTercera página',
      );

      expect(text, 'Primera página\n\nSegunda página\n\nTercera página');
    });

    test('joins simple line breaks but preserves paragraph breaks', () {
      final text = TextCleaner.cleanText(
        'Texto de una línea\ncontinuación\nfin.\n\nOtro párrafo.',
      );

      expect(text, 'Texto de una línea continuación fin.\n\nOtro párrafo.');
    });

    test('converts list bullets into natural pauses', () {
      expect(
        TextCleaner.cleanText('Primer punto\n- segundo punto\n• tercer punto'),
        'Primer punto. segundo punto. tercer punto',
      );
    });
  });
}
