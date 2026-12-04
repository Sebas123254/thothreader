import 'dart:typed_data';

import 'pdf_file_bytes_stub.dart'
    if (dart.library.io) 'pdf_file_bytes_io.dart'
    as platform;

Future<Uint8List?> readPdfFileBytes(String? path) =>
    platform.readPdfFileBytes(path);
