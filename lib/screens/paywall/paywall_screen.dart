import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/billing/purchase_service.dart';

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});

  static const _benefits = [
    'Unlimited document signing',
    'Multiple signature profiles',
    'Sign PDF forms & images',
    'Export & share signed docs',
    'No ads — ever',
  ];

  @override
  Widget build(BuildContext context) {
    final purchase = context.watch<PurchaseService>();
    final cs = Theme.of(context).colorScheme;
    final annualProduct = purchase.products.where((p) => p.id.contains('annual')).isEmpty
        ? null
        : purchase.products.firstWhere((p) => p.id.contains('annual'));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon:  const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: const Text('Upgrade to Pro'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Container(
                width:        80,
                height:       80,
                margin:       const EdgeInsets.symmetric(horizontal: 140),
                decoration:   BoxDecoration(
                  color:        cs.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(LucideIcons.crown, size: 40, color: cs.primary),
              ),
              const SizedBox(height: 20),
              const Text(
                'SignForge Pro',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Everything you need to sign documents professionally',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color:    cs.onSurface.withValues(alpha:0.6),
                ),
              ),
              const SizedBox(height: 28),
              ..._benefits.map((f) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: cs.primary, size: 22),
                    const SizedBox(width: 12),
                    Text(f, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  ],
                ),
              )),
              const Spacer(),
              if (purchase.products.isEmpty)
                Text(
                  'Connect to the internet to view pricing.\nAll free features work offline.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cs.onSurface.withValues(alpha:0.55), fontSize: 14),
                )
              else ...[
                if (annualProduct != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: cs.primary.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      '7-day free trial, then ${annualProduct.price}/year. Cancel anytime in Google Play before the trial ends.',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: cs.onPrimaryContainer),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ...purchase.products.map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FilledButton(
                    onPressed: () => purchase.purchase(p),
                    child: Text('${p.title} — ${p.price}'),
                  ),
                )),
              ],
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => purchase.restore(),
                child: const Text('Restore Purchases'),
              ),
              const SizedBox(height: 8),
              Text(
                'Subscriptions renew automatically. Cancel anytime in Google Play.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: cs.onSurface.withValues(alpha:0.45)),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
