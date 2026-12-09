import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/billing/purchase_service.dart';

/// Wraps a widget behind the Pro gate.
/// If the user is NOT Pro, shows a locked overlay prompting upgrade.
class ProGateScaffold extends StatelessWidget {
  const ProGateScaffold({super.key, required this.child, this.featureName});
  final Widget  child;
  final String? featureName;

  @override
  Widget build(BuildContext context) {
    final isPro = context.watch<PurchaseService>().isPro;
    if (isPro) return child;
    return _LockedOverlay(featureName: featureName, child: child);
  }
}

class _LockedOverlay extends StatelessWidget {
  const _LockedOverlay({required this.child, this.featureName});
  final Widget  child;
  final String? featureName;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Stack(
      children: [
        // Blurred background hint
        IgnorePointer(child: Opacity(opacity: 0.3, child: child)),
        // Lock overlay
        Center(
          child: Container(
            margin:  const EdgeInsets.all(32),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color:        cs.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color:      Colors.black.withValues(alpha: 0.15),
                  blurRadius: 20,
                  offset:     const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_rounded, size: 48, color: cs.primary),
                const SizedBox(height: 16),
                Text(
                  featureName != null ? '$featureName — Pro Feature' : 'Pro Feature',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Upgrade to SignForge Pro to unlock unlimited signing and all features.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color:    cs.onSurface.withValues(alpha: 0.6),
                    height:   1.5,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => context.push('/paywall'),
                    child:     const Text('Upgrade to Pro'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
