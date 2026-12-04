import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:thothreader/core/services/text_quality.dart';
import 'package:thothreader/data/services/pdf_file_bytes.dart';
import 'package:thothreader/presentation/providers/pdf_provider.dart';
import 'package:thothreader/presentation/pages/reader_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(readingSessionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('ThothReader')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Session: ${session.title}'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _selectPdf,
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Subir PDF'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectPdf() async {
    final pageContext = context;
    setState(() => _isLoading = true);

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );
      if (!pageContext.mounted) return;

      debugPrint(
        'PDF selector result: ${result == null ? 'cancelled' : result.files.map((file) => file.name).join(', ')}',
      );
      if (result == null) return;

      if (result.files.isEmpty) {
        ScaffoldMessenger.of(pageContext).showSnackBar(
          const SnackBar(
            content: Text('No se pudo acceder al archivo seleccionado.'),
          ),
        );
        return;
      }

      final file = result.files.single;
      Uint8List? bytes = file.bytes;
      debugPrint('PDF bytes from selector: ${bytes?.length ?? 'null'}');
      if (bytes == null && file.path != null) {
        bytes = await readPdfFileBytes(file.path);
        if (!pageContext.mounted) return;
        if (bytes != null) {
          debugPrint('PDF bytes read from path: ${bytes.length}');
        }
      }

      if (bytes == null) {
        ScaffoldMessenger.of(pageContext).showSnackBar(
          const SnackBar(
            content: Text('No se pudo leer el archivo PDF seleccionado.'),
          ),
        );
        return;
      }

      await ref.read(readingSessionProvider.notifier).loadPdf(bytes, file.name);
      if (!pageContext.mounted) return;

      final currentSession = ref.read(readingSessionProvider);
      if (currentSession.sentences.isEmpty) {
        ScaffoldMessenger.of(pageContext).showSnackBar(
          const SnackBar(
            content: Text(
              'Este PDF no tiene texto seleccionable (parece escaneado)',
            ),
          ),
        );
      } else {
        if (TextQuality.looksBroken(
          currentSession.sentences.map((sentence) => sentence.text).join(' '),
        )) {
          ScaffoldMessenger.of(pageContext).showSnackBar(
            const SnackBar(
              content: Text(
                'Este PDF tiene un formato complejo (tablas o columnas) '
                'y la lectura puede sonar mal.',
              ),
            ),
          );
        }
        Navigator.push(
          pageContext,
          MaterialPageRoute(
            builder: (context) => ReaderPage(session: currentSession),
          ),
        );
      }
    } on Exception catch (error) {
      debugPrint('Error processing selected PDF: $error');
      if (!pageContext.mounted) return;
      ScaffoldMessenger.of(pageContext).showSnackBar(
        const SnackBar(
          content: Text('No se pudo procesar el PDF. Verifica que sea válido.'),
        ),
      );
    } finally {
      if (pageContext.mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
