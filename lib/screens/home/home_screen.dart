import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SignForge',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon:    const Icon(LucideIcons.crown),
            tooltip: 'Go Pro',
            onPressed: () => context.push('/paywall'),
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
                width:        96,
                height:       96,
                decoration:   BoxDecoration(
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
                style: TextStyle(
                  fontSize: 15,
                  color: cs.onSurface.withValues(alpha: 0.55),
                ),
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: () {},
                icon:  const Icon(LucideIcons.upload),
                label: const Text('Import Document'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon:  const Icon(LucideIcons.penLine),
        label: const Text('Sign'),
      ),
    );
  }
}
