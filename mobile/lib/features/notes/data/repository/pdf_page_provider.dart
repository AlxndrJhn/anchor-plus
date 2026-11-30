import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'attachment_file_provider.dart';

part 'pdf_page_provider.g.dart';

/// A picture of a PDF's first page, as a PNG file kept between runs; null
/// while the PDF isn't here (offline) or when it can't be drawn.
///
/// Drawn once per attachment and kept in the app's cache folder.
@Riverpod(retry: _noRetry)
Future<String?> pdfFirstPage(Ref ref, AttachmentFileKey key) async {
  final dir = Directory(
    p.join((await getApplicationCacheDirectory()).path, 'pdf-pages'),
  );
  final page = File(p.join(dir.path, '${key.attachmentId}.png'));
  if (page.existsSync() && page.lengthSync() > 0) return page.path;

  final pdf = await ref.watch(attachmentFileProvider(key).future);
  if (pdf == null) return null;
  try {
    final bytes = await File(pdf).readAsBytes();
    // An A4 or Letter page comes out about 800 pixels wide.
    final raster = await Printing.raster(
      bytes,
      pages: const [0],
      dpi: 96,
    ).first;
    final png = await raster.toPng();
    await dir.create(recursive: true);
    // Written whole, then moved in place, so a half-written page is never
    // taken for a whole one.
    final partial = File('${page.path}.part');
    await partial.writeAsBytes(png, flush: true);
    await partial.rename(page.path);
    return page.path;
  } on Object {
    return null;
  }
}

Duration? _noRetry(int retryCount, Object error) => null;
