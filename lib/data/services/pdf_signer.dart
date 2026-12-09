import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:uuid/uuid.dart';

/// Signs a PDF by rastering each page, compositing the signature on the
/// target page, then rebuilding a new PDF from the page images.
class PdfSigner {
  Future<String> signPdf({
    required String    originalPath,
    required Uint8List signaturePng,
    required int       targetPage,
    required double    normX,
    required double    normY,
    required double    normW,
    required double    normH,
  }) async {
    final pdfBytes = await File(originalPath).readAsBytes();

    // Raster all pages at 150 dpi
    final pages = <img.Image>[];
    await for (final raster in Printing.raster(pdfBytes, dpi: 150)) {
      pages.add(img.Image.fromBytes(
        width:       raster.width,
        height:      raster.height,
        bytes:       raster.pixels.buffer,
        format:      img.Format.uint8,
        numChannels: 4,
      ));
    }
    if (pages.isEmpty) throw Exception('PDF raster returned no pages');

    // Composite signature on target page
    final sigImage = img.decodeImage(signaturePng);
    if (sigImage == null) throw Exception('Cannot decode signature PNG');

    final idx    = targetPage.clamp(0, pages.length - 1);
    final page   = pages[idx];
    final sigW   = (page.width  * normW).round().clamp(10, page.width);
    final sigH   = (page.height * normH).round().clamp(10, page.height);
    final scaled = img.copyResize(sigImage, width: sigW, height: sigH);
    final px     = (page.width  * normX).round().clamp(0, page.width  - sigW);
    final py     = (page.height * normY).round().clamp(0, page.height - sigH);
    img.compositeImage(page, scaled, dstX: px, dstY: py);

    // Rebuild PDF
    final doc = pw.Document();
    for (final pi in pages) {
      final pngBytes = img.encodePng(pi);
      doc.addPage(pw.Page(
        pageFormat: PdfPageFormat(
          pi.width.toDouble(),
          pi.height.toDouble(),
        ),
        build: (_) => pw.Image(pw.MemoryImage(pngBytes), fit: pw.BoxFit.contain),
      ));
    }

    final appDir    = await getApplicationDocumentsDirectory();
    final signedDir = Directory('${appDir.path}/documents/signed');
    await signedDir.create(recursive: true);
    final dest = '${signedDir.path}/${const Uuid().v4()}.pdf';
    await File(dest).writeAsBytes(await doc.save());
    return dest;
  }

  /// Rasters the first page for preview. Returns null if it fails.
  static Future<Uint8List?> rasterFirstPage(String pdfPath, {double dpi = 150}) async {
    final bytes = await File(pdfPath).readAsBytes();
    await for (final raster in Printing.raster(bytes, dpi: dpi, pages: [0])) {
      final pi = img.Image.fromBytes(
        width:       raster.width,
        height:      raster.height,
        bytes:       raster.pixels.buffer,
        format:      img.Format.uint8,
        numChannels: 4,
      );
      return img.encodePng(pi);
    }
    return null;
  }
}
