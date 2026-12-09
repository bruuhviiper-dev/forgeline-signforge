import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/common/app_state.dart';
import '../../core/billing/purchase_service.dart';
import '../../data/services/notification_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final purchase = context.watch<PurchaseService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          if (!purchase.isPro)
            _Tile(
              icon:     Icons.workspace_premium,
              title:    'Upgrade to Pro',
              subtitle: 'Unlimited signing & all features',
              color:    Theme.of(context).colorScheme.primary,
              onTap:    () => context.push('/paywall'),
            ),
          const _SectionHeader('Notifications'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title:     const Text('Daily reminders'),
            subtitle:  const Text('Remind me to sign pending documents'),
            value:     appState.notifsEnabled,
            onChanged: (v) async {
              final notifSvc = NotificationService();
              await notifSvc.init();
              final granted  = v ? await notifSvc.requestPermission() : true;
              if (granted) {
                await appState.setNotifsEnabled(v);
                await notifSvc.scheduleDailyReminder(enabled: v);
              }
            },
          ),
          const _SectionHeader('Appearance'),
          _ThemeTile(appState: appState),
          const _SectionHeader('More from Forgeline'),
          _Tile(
            icon:  Icons.document_scanner,
            title: 'ScanForge',
            subtitle: 'PDF Scanner & OCR',
            onTap: () => launchUrl(Uri.parse(
              'https://play.google.com/store/apps/details?id=com.forgelinelabs.scanforge',
            )),
          ),
          _Tile(
            icon:  Icons.picture_as_pdf,
            title: 'PDFForge',
            subtitle: 'PDF Reader & Editor',
            onTap: () => launchUrl(Uri.parse(
              'https://play.google.com/store/apps/details?id=com.forgelinelabs.pdfforge',
            )),
          ),
          _Tile(
            icon:  Icons.qr_code_scanner,
            title: 'QRForge',
            subtitle: 'QR Code Scanner & Generator',
            onTap: () => launchUrl(Uri.parse(
              'https://play.google.com/store/apps/details?id=com.forgelinelabs.qrforge',
            )),
          ),
          _Tile(
            icon:  Icons.folder_outlined,
            title: 'FileForge',
            subtitle: 'File Manager & Storage Organizer',
            onTap: () => launchUrl(Uri.parse(
              'https://play.google.com/store/apps/details?id=com.forgelinelabs.fileforge',
            )),
          ),
          const _SectionHeader('Account'),
          _Tile(
            icon:  Icons.restore,
            title: 'Restore Purchases',
            onTap: () => purchase.restore(),
          ),
          const _SectionHeader('Legal'),
          _Tile(
            icon:  Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            onTap: () => launchUrl(Uri.parse(
              'https://bruuhviiper-dev.github.io/privacidade-signforge.html',
            )),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize:   11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.color,
    required this.onTap,
  });

  final IconData icon;
  final String   title;
  final String?  subtitle;
  final Color?   color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading:  Icon(icon, color: color),
      title:    Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap:    onTap,
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading:  const Icon(Icons.brightness_6_outlined),
      title:    const Text('Theme'),
      subtitle: Text(_label(appState.themeMode)),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: () => _showPicker(context),
    );
  }

  String _label(ThemeMode mode) => switch (mode) {
    ThemeMode.light  => 'Light',
    ThemeMode.dark   => 'Dark',
    ThemeMode.system => 'System default',
  };

  void _showPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: RadioGroup<ThemeMode>(
          groupValue: appState.themeMode,
          onChanged: (m) {
            if (m != null) appState.setThemeMode(m);
            Navigator.pop(ctx);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: ThemeMode.values
                .map((m) => RadioListTile<ThemeMode>(
                      title: Text(_label(m)),
                      value: m,
                    ))
                .toList(),
          ),
        ),
      ),
    );
  }
}
