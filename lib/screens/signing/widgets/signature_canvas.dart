import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// A freehand drawing canvas that captures touch strokes.
/// Call [toImage] to export a transparent PNG of the signature.
class SignatureCanvas extends StatefulWidget {
  const SignatureCanvas({super.key, required this.controller});
  final SignatureController controller;

  @override
  State<SignatureCanvas> createState() => _SignatureCanvasState();
}

class _SignatureCanvasState extends State<SignatureCanvas> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() => setState(() {});

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:   'Signature drawing area',
      hint:    'Draw your signature here',
      child: GestureDetector(
        onPanStart:  (d) => widget.controller._startStroke(d.localPosition),
        onPanUpdate: (d) => widget.controller._addPoint(d.localPosition),
        onPanEnd:    (_) => widget.controller._endStroke(),
        child: CustomPaint(
          painter: _SignaturePainter(
            strokes:     widget.controller._strokes,
            strokeColor: widget.controller.strokeColor,
            strokeWidth: widget.controller.strokeWidth,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter({
    required this.strokes,
    required this.strokeColor,
    required this.strokeWidth,
  });

  final List<List<Offset>> strokes;
  final Color strokeColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color       = strokeColor
      ..strokeWidth = strokeWidth
      ..strokeCap   = StrokeCap.round
      ..strokeJoin  = StrokeJoin.round
      ..style       = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.length < 2) continue;
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (var i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_SignaturePainter old) =>
      old.strokes != strokes || old.strokeColor != strokeColor;
}

class SignatureController extends ChangeNotifier {
  SignatureController({
    this.strokeColor = Colors.black,
    this.strokeWidth = 3.0,
  });

  final List<List<Offset>> _strokes = [];
  Color strokeColor;
  double strokeWidth;

  bool get isEmpty => _strokes.isEmpty;

  void _startStroke(Offset p) {
    _strokes.add([p]);
    notifyListeners();
  }

  void _addPoint(Offset p) {
    if (_strokes.isEmpty) return;
    _strokes.last.add(p);
    notifyListeners();
  }

  void _endStroke() => notifyListeners();

  void clear() {
    _strokes.clear();
    notifyListeners();
  }

  /// Renders strokes to a PNG at [width]×[height] with transparent background.
  Future<Uint8List?> toPng({double width = 600, double height = 200}) async {
    if (isEmpty) return null;

    // Find bounding box of all strokes
    double minX = double.infinity, minY = double.infinity;
    double maxX = 0, maxY = 0;
    for (final s in _strokes) {
      for (final p in s) {
        if (p.dx < minX) minX = p.dx;
        if (p.dy < minY) minY = p.dy;
        if (p.dx > maxX) maxX = p.dx;
        if (p.dy > maxY) maxY = p.dy;
      }
    }

    final recorder = ui.PictureRecorder();
    final canvas   = Canvas(recorder, Rect.fromLTWH(0, 0, width, height));

    // Scale strokes to fit output size
    final srcW = (maxX - minX).clamp(1.0, double.infinity);
    final srcH = (maxY - minY).clamp(1.0, double.infinity);
    final scale = (width / srcW).clamp(0.5, (height / srcH).clamp(0.5, 5.0));
    canvas.translate(
      (width  - srcW * scale) / 2 - minX * scale,
      (height - srcH * scale) / 2 - minY * scale,
    );
    canvas.scale(scale);

    final paint = Paint()
      ..color       = strokeColor
      ..strokeWidth = strokeWidth
      ..strokeCap   = StrokeCap.round
      ..strokeJoin  = StrokeJoin.round
      ..style       = PaintingStyle.stroke;

    for (final s in _strokes) {
      if (s.length < 2) continue;
      final path = Path()..moveTo(s.first.dx, s.first.dy);
      for (var i = 1; i < s.length; i++) {
        path.lineTo(s[i].dx, s[i].dy);
      }
      canvas.drawPath(path, paint);
    }

    final picture = recorder.endRecording();
    final img     = await picture.toImage(width.toInt(), height.toInt());
    final bytes   = await img.toByteData(format: ui.ImageByteFormat.png);
    return bytes?.buffer.asUint8List();
  }
}
