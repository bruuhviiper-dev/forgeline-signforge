import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../data/models/signed_document.dart';

class DocumentCard extends StatelessWidget {
  const DocumentCard({
    super.key,
    required this.doc,
    required this.onTap,
    required this.onDelete,
  });

  final SignedDocument doc;
  final VoidCallback   onTap;
  final VoidCallback   onDelete;

  @override
  Widget build(BuildContext context) {
    final cs    = Theme.of(context).colorScheme;
    final isPdf = doc.type == 'pdf';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width:  44,
          height: 44,
          decoration: BoxDecoration(
            color:        cs.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            isPdf ? LucideIcons.fileText : LucideIcons.image,
            color: cs.primary,
            size:  22,
          ),
        ),
        title: Text(
          doc.name,
          maxLines:  1,
          overflow:  TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        subtitle: Row(
          children: [
            Text(
              _formatDate(doc.createdAt),
              style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.5)),
            ),
            if (doc.isSigned) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color:        const Color(0xFF10B981).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text(
                  'Signed',
                  style: TextStyle(
                    fontSize:   10,
                    fontWeight: FontWeight.w700,
                    color:      Color(0xFF10B981),
                  ),
                ),
              ),
            ],
          ],
        ),
        trailing: PopupMenuButton<_Action>(
          icon: Icon(LucideIcons.moreVertical, size: 18, color: cs.onSurface.withValues(alpha: 0.5)),
          onSelected: (a) {
            if (a == _Action.delete) onDelete();
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: _Action.delete, child: Text('Delete')),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays == 0)  return 'Today';
    if (diff.inDays == 1)  return 'Yesterday';
    if (diff.inDays < 7)   return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

enum _Action { delete }
