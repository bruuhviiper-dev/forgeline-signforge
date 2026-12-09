import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});
  final Widget child;

  int _tabIndex(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    if (loc.startsWith('/signatures')) return 1;
    if (loc.startsWith('/settings'))   return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final idx = _tabIndex(context);
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) {
          switch (i) {
            case 0:  context.go('/');
            case 1:  context.go('/signatures');
            case 2:  context.go('/settings');
          }
        },
        destinations: const [
          NavigationDestination(
            icon:  Icon(LucideIcons.fileSignature),
            label: 'Documents',
          ),
          NavigationDestination(
            icon:  Icon(LucideIcons.penLine),
            label: 'Signatures',
          ),
          NavigationDestination(
            icon:  Icon(LucideIcons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
