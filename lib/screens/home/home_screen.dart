import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../data/models/signed_document.dart';
import '../../data/services/document_service.dart';
import 'widgets/document_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final svc = context.watch<DocumentService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('SignForge', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon:    const Icon(LucideIcons.crown),
            tooltip: 'Go Pro',
            onPressed: () => context.push('/paywall'),
          ),
        ],
      ),
      body: svc.loading
          ? const Center(child: CircularProgressIndicator())
          : svc.documents.isEmpty
              ? _EmptyState(onImport: () => _import(context, svc))
              : ListView.builder(
                  padding:     const EdgeInsets.all(16),
                  itemCount:   svc.documents.length,
                  itemBuilder: (_, i) {
                    final doc = svc.documents[i];
                    return DocumentCard(
                      doc:      doc,
                      onTap:    () => context.push('/document/${doc.id}'),
                      onDelete: () => _confirmDelete(context, svc, doc),
                    );
                  },
                ),
      floatingActionButton: svc.documents.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _import(context, svc),
              icon:  const Icon(LucideIcons.upload),
              label: const Text('Import'),
            ),
    );
  }

  Future<void> _import(BuildContext context, DocumentService svc) async {
    final doc = await svc.importDocument();
    if (doc != null && context.mounted) {
      context.push('/document/${doc.id}');
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    DocumentService svc,
    SignedDocument doc,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title:   const Text('Delete document?'),
        content: Text('Remove "${doc.name}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child:     const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true) await svc.deleteDocument(doc);
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onImport});
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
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
              child: Icon(LucideIcons.fileSignature, size: 48, color: cs.primary),
            ),
            const SizedBox(height: 24),
            const Text(
              'No documents yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Import a PDF or image to place your signature',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: cs.onSurface.withValues(alpha: 0.55)),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: onImport,
              icon:  const Icon(LucideIcons.upload),
              label: const Text('Import Document'),
            ),
          ],
        ),
      ),
    );
  }
}
