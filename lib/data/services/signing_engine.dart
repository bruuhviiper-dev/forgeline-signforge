import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Composites a signature PNG onto an image document.
/// [normX], [normY] = top-left of signature (0.0–1.0 of document size).
/// [normW], [normH] = size of signature (0.0–1.0 of document size).
/// PDF compositing is deferred to Phase 4.
class SigningEngine {
  Future<String> signImage({
    required String    originalPath,
    required Uint8List signaturePng,
    required double    normX,
    required double    normY,
    required double    normW,
    required double    normH,
  }) async {
    final origBytes = await File(originalPath).readAsBytes();
    final origImage = img.decodeImage(origBytes);
    if (origImage == null) throw Exception('Cannot decode image: $originalPath');

    final sigImage = img.decodeImage(signaturePng);
    if (sigImage == null) throw Exception('Cannot decode signature PNG');

    final sigW = (origImage.width  * normW).round().clamp(10, origImage.width);
    final sigH = (origImage.height * normH).round().clamp(10, origImage.height);
    final scaled = img.copyResize(sigImage, width: sigW, height: sigH);

    final x = (origImage.width  * normX).round().clamp(0, origImage.width  - sigW);
    final y = (origImage.height * normY).round().clamp(0, origImage.height - sigH);

    img.compositeImage(origImage, scaled, dstX: x, dstY: y);

    final appDir    = await getApplicationDocumentsDirectory();
    final signedDir = Directory('${appDir.path}/documents/signed');
    await signedDir.create(recursive: true);

    final id   = const Uuid().v4();
    final ext  = originalPath.split('.').last.toLowerCase();
    final dest = '${signedDir.path}/$id.$ext';

    final outBytes = ext == 'png'
        ? img.encodePng(origImage)
        : img.encodeJpg(origImage, quality: 90);
    await File(dest).writeAsBytes(outBytes);
    return dest;
  }
}
