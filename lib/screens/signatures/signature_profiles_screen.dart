import 'dart:io';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../data/models/signature_profile.dart';
import '../../data/services/db_service.dart';
import '../../data/services/signature_service.dart';
import '../../shared/widgets/pro_gate_scaffold.dart';

/// Manage saved signature profiles — Pro feature.
class SignatureProfilesScreen extends StatefulWidget {
  const SignatureProfilesScreen({super.key});

  @override
  State<SignatureProfilesScreen> createState() => _SignatureProfilesScreenState();
}

class _SignatureProfilesScreenState extends State<SignatureProfilesScreen> {
  late final SignatureService _svc;
  List<SignatureProfile> _profiles = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _svc = SignatureService(context.read<DbService>());
    _load();
  }

  Future<void> _load() async {
    final profiles = await _svc.listProfiles();
    if (mounted) setState(() { _profiles = profiles; _loading = false; });
  }

  Future<void> _delete(SignatureProfile p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title:   const Text('Delete signature?'),
        content: Text('Remove "${p.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _svc.deleteProfile(p);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProGateScaffold(
      featureName: 'Signature Profiles',
      child: Scaffold(
        appBar: AppBar(title: const Text('My Signatures')),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _profiles.isEmpty
                ? _EmptyState()
                : ListView.builder(
                    padding:     const EdgeInsets.all(16),
                    itemCount:   _profiles.length,
                    itemBuilder: (_, i) => _ProfileCard(
                      profile:  _profiles[i],
                      onDelete: () => _delete(_profiles[i]),
                    ),
                  ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.penLine, size: 64, color: cs.primary),
          const SizedBox(height: 20),
          const Text('No saved signatures',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(
            'Sign a document to save a signature profile',
            style: TextStyle(color: cs.onSurface.withValues(alpha: 0.55)),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile, required this.onDelete});
  final SignatureProfile profile;
  final VoidCallback     onDelete;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: File(profile.imagePath).existsSync()
              ? Image.file(File(profile.imagePath), width: 56, height: 40, fit: BoxFit.contain)
              : Container(
                  width: 56, height: 40,
                  color: cs.primaryContainer,
                  child: Icon(LucideIcons.penLine, color: cs.primary, size: 20),
                ),
        ),
        title:    Text(profile.name,
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(_formatDate(profile.createdAt),
            style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.5))),
        trailing: IconButton(
          icon:  const Icon(LucideIcons.trash2, size: 18),
          color: cs.onSurface.withValues(alpha: 0.4),
          onPressed: onDelete,
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
