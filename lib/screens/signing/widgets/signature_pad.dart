import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'signature_canvas.dart';

/// Three-tab widget to capture a signature (draw / type / photo).
/// [onConfirm] delivers the PNG bytes.
class SignaturePad extends StatefulWidget {
  const SignaturePad({super.key, required this.onConfirm});
  final void Function(Uint8List png) onConfirm;

  @override
  State<SignaturePad> createState() => _SignaturePadState();
}

class _SignaturePadState extends State<SignaturePad>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  final _controller = SignatureController(strokeColor: Colors.black);
  final _textCtrl   = TextEditingController();
  Uint8List? _cameraBytes;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    _controller.dispose();
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFromCamera() async {
    final picker = ImagePicker();
    final img    = await picker.pickImage(source: ImageSource.camera, imageQuality: 90);
    if (img == null) return;
    final bytes = await img.readAsBytes();
    setState(() => _cameraBytes = bytes);
  }

  Future<void> _confirm() async {
    final idx = _tab.index;
    Uint8List? png;

    if (idx == 0) {
      png = await _controller.toPng();
    } else if (idx == 1) {
      png = await _typeSignatureToPng(_textCtrl.text.trim());
    } else {
      png = _cameraBytes;
    }

    if (png != null && mounted) widget.onConfirm(png);
  }

  Future<Uint8List?> _typeSignatureToPng(String text) async {
    if (text.isEmpty) return null;
    const w = 600.0, h = 160.0;
    final recorder = ui.PictureRecorder();
    final canvas   = Canvas(recorder, const Rect.fromLTWH(0, 0, w, h));
    final tp = TextPainter(
      text: TextSpan(
        text:  text,
        style: GoogleFonts.pacifico(fontSize: 64, color: Colors.black),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: w - 32);
    tp.paint(canvas, Offset((w - tp.width) / 2, (h - tp.height) / 2));
    final picture = recorder.endRecording();
    final img     = await picture.toImage(w.toInt(), h.toInt());
    final bytes   = await img.toByteData(format: ui.ImageByteFormat.png);
    return bytes?.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TabBar(
          controller: _tab,
          tabs: const [
            Tab(icon: Icon(LucideIcons.penLine), text: 'Draw'),
            Tab(icon: Icon(LucideIcons.type),    text: 'Type'),
            Tab(icon: Icon(LucideIcons.camera),  text: 'Photo'),
          ],
        ),
        SizedBox(
          height: 200,
          child: TabBarView(
            controller: _tab,
            children: [
              // Draw
              Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      border:       Border.all(color: cs.outlineVariant),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    margin: const EdgeInsets.all(8),
                    child: SignatureCanvas(controller: _controller),
                  ),
                  Positioned(
                    top: 12, right: 12,
                    child: TextButton.icon(
                      onPressed: _controller.clear,
                      icon:  const Icon(LucideIcons.rotateCcw, size: 16),
                      label: const Text('Clear'),
                    ),
                  ),
                ],
              ),
              // Type
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _textCtrl,
                  style:      GoogleFonts.pacifico(fontSize: 28),
                  textAlign:  TextAlign.center,
                  decoration: const InputDecoration(
                    hintText: 'Your name',
                    border:   OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              // Camera / gallery
              Center(
                child: _cameraBytes != null
                    ? Image.memory(_cameraBytes!, fit: BoxFit.contain, height: 180)
                    : TextButton.icon(
                        onPressed: _pickFromCamera,
                        icon:  const Icon(LucideIcons.camera),
                        label: const Text('Take a photo of your signature'),
                      ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _confirm,
              child:     const Text('Use this signature'),
            ),
          ),
        ),
      ],
    );
  }
}
