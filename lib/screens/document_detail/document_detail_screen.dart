import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../data/services/document_service.dart';
import '../../data/services/export_service.dart';
import '../signing/signing_screen.dart';

class DocumentDetailScreen extends StatelessWidget {
  const DocumentDetailScreen({super.key, required this.docId});
  final String docId;

  @override
  Widget build(BuildContext context) {
    final svc = context.watch<DocumentService>();
    final cs  = Theme.of(context).colorScheme;

    final doc = svc.documents.where((d) => d.id == docId).firstOrNull;
    if (doc == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.pop();
      });
      return const SizedBox.shrink();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(doc.name, overflow: TextOverflow.ellipsis),
        actions: [
          if (doc.isSigned)
            IconButton(
              icon:    const Icon(LucideIcons.share2),
              tooltip: 'Share signed document',
              onPressed: () => ExportService().shareFile(
                doc.signedPath!,
                subject: doc.name,
              ),
            ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width:  96,
                height: 96,
                decoration: BoxDecoration(
                  color:        cs.primaryContainer,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(
                  doc.type == 'pdf' ? LucideIcons.fileText : LucideIcons.image,
                  size:  48,
                  color: cs.primary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                doc.name,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                doc.isSigned ? 'Document signed' : 'Not yet signed — tap Sign below',
                style: TextStyle(
                  color: doc.isSigned
                      ? const Color(0xFF10B981)
                      : cs.onSurface.withValues(alpha: 0.5),
                ),
              ),
              if (doc.isSigned) ...[
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: () => ExportService().shareFile(
                    doc.signedPath!,
                    subject: doc.name,
                  ),
                  icon:  const Icon(LucideIcons.share2),
                  label: const Text('Share Signed Document'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SigningScreen(doc: doc),
                    ),
                  ),
                  icon:  const Icon(LucideIcons.penLine),
                  label: const Text('Re-sign'),
                ),
              ],
            ],
          ),
        ),
      ),
      floatingActionButton: doc.isSigned
          ? null
          : FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SigningScreen(doc: doc),
                ),
              ),
              icon:  const Icon(LucideIcons.penLine),
              label: const Text('Sign Document'),
            ),
    );
  }
}
