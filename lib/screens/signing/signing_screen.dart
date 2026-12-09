import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/billing/purchase_service.dart';
import '../../core/common/app_state.dart';
import '../../data/models/signed_document.dart';
import '../../data/services/document_service.dart';
import '../../data/services/pdf_signer.dart';
import '../../data/services/rate_service.dart';
import '../../data/services/signature_service.dart';
import '../../data/services/signing_engine.dart';
import 'widgets/signature_pad.dart';

/// Full signing flow:
/// 1. Show document preview
/// 2. Signature pad (draw/type/photo) via bottom sheet
/// 3. Drag signature overlay to position it
/// 4. Confirm → SigningEngine composites → markSigned
class SigningScreen extends StatefulWidget {
  const SigningScreen({super.key, required this.doc});
  final SignedDocument doc;

  @override
  State<SigningScreen> createState() => _SigningScreenState();
}

class _SigningScreenState extends State<SigningScreen> {
  Uint8List? _signaturePng;

  // Normalised signature position/size (relative to preview widget)
  double _normX = 0.1;
  double _normY = 0.7;
  final double _normW = 0.4;
  final double _normH = 0.15;

  bool _saving = false;

  void _openSignaturePad() {
    showModalBottomSheet<void>(
      context:        context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SignaturePad(
        onConfirm: (png) {
          setState(() => _signaturePng = png);
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<void> _save() async {
    if (_signaturePng == null) return;

    // Free tier check
    final appState = context.read<AppState>();
    final isPro    = context.read<PurchaseService>().isPro;
    if (!isPro && appState.freeLimitReached) {
      if (mounted) context.push('/paywall');
      return;
    }

    setState(() => _saving = true);

    try {
      final engine    = SigningEngine();
      final sigSvc    = SignatureService(context.read());
      final docSvc    = context.read<DocumentService>();

      // Save signature profile
      final profile = await sigSvc.saveProfile(
        name:     'Signature ${DateTime.now().millisecondsSinceEpoch}',
        pngBytes: _signaturePng!,
      );

      // Composite onto document
      String signedPath;
      if (widget.doc.type == 'pdf') {
        signedPath = await PdfSigner().signPdf(
          originalPath: widget.doc.originalPath,
          signaturePng: _signaturePng!,
          targetPage:   0,
          normX:        _normX,
          normY:        _normY,
          normW:        _normW,
          normH:        _normH,
        );
      } else {
        signedPath = await engine.signImage(
          originalPath: widget.doc.originalPath,
          signaturePng: _signaturePng!,
          normX: _normX,
          normY: _normY,
          normW: _normW,
          normH: _normH,
        );
      }

      await docSvc.markSigned(
        widget.doc.id,
        signedPath,
        signatureId: profile.id,
      );

      if (!isPro) await appState.recordSigning();
      await RateService().registerPositiveAction();

      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error signing: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.doc.name, overflow: TextOverflow.ellipsis),
        actions: [
          if (_signaturePng != null && !_saving)
            FilledButton(
              onPressed: _save,
              child:     const Text('Save'),
            ),
          if (_saving)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child:   CircularProgressIndicator(),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // Document preview
          _DocumentPreview(doc: widget.doc),

          // Draggable signature overlay
          if (_signaturePng != null)
            _DraggableSignature(
              png:    _signaturePng!,
              normX:  _normX,
              normY:  _normY,
              normW:  _normW,
              normH:  _normH,
              onMoved: (nx, ny) => setState(() { _normX = nx; _normY = ny; }),
            ),
        ],
      ),
      floatingActionButton: _signaturePng == null
          ? FloatingActionButton.extended(
              onPressed:  _openSignaturePad,
              icon:       const Icon(LucideIcons.penLine),
              label:      const Text('Add Signature'),
            )
          : FloatingActionButton(
              onPressed:  _openSignaturePad,
              tooltip:    'Change signature',
              child:      const Icon(LucideIcons.refreshCw),
            ),
    );
  }
}

class _DocumentPreview extends StatelessWidget {
  const _DocumentPreview({required this.doc});
  final SignedDocument doc;

  @override
  Widget build(BuildContext context) {
    if (doc.type == 'image') {
      return Semantics(
        label: 'Document image preview',
        child: SizedBox.expand(
          child: InteractiveViewer(
            child: Image.file(File(doc.originalPath), fit: BoxFit.contain),
          ),
        ),
      );
    }
    // PDF: raster first page as preview image
    return FutureBuilder<Uint8List?>(
      future: PdfSigner.rasterFirstPage(doc.originalPath),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final bytes = snap.data;
        if (bytes == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.fileText, size: 80,
                    color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 12),
                const Text('Could not preview PDF',
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }
        return SizedBox.expand(
          child: InteractiveViewer(
            child: Image.memory(bytes, fit: BoxFit.contain),
          ),
        );
      },
    );
  }
}

class _DraggableSignature extends StatelessWidget {
  const _DraggableSignature({
    required this.png,
    required this.normX,
    required this.normY,
    required this.normW,
    required this.normH,
    required this.onMoved,
  });

  final Uint8List png;
  final double normX, normY, normW, normH;
  final void Function(double nx, double ny) onMoved;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, constraints) {
      final w = constraints.maxWidth;
      final h = constraints.maxHeight;
      final left = normX * w;
      final top  = normY * h;
      final sw   = normW * w;
      final sh   = normH * h;

      return Stack(
        children: [
          Positioned(
            left:   left,
            top:    top,
            width:  sw,
            height: sh,
            child: Semantics(
              label: 'Signature overlay — drag to position',
              child: GestureDetector(
                onPanUpdate: (d) {
                  final nx = ((left + d.delta.dx) / w).clamp(0.0, 1.0 - normW);
                  final ny = ((top  + d.delta.dy) / h).clamp(0.0, 1.0 - normH);
                  onMoved(nx, ny);
                },
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    ),
                  ),
                  child: Image.memory(png, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}
