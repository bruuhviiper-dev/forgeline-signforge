import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/billing/purchase_service.dart';
import 'core/common/app_state.dart';
import 'core/theme/app_theme.dart';
import 'data/services/db_service.dart';
import 'data/services/document_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/signature_service.dart';
import 'data/services/signing_engine.dart';
import 'navigation/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState  = AppState();
  final purchase  = PurchaseService();
  final dbSvc     = DbService();
  final docSvc    = DocumentService(dbSvc);
  final sigSvc    = SignatureService(dbSvc);
  final notifSvc  = NotificationService();
  await appState.init();
  await purchase.init();
  await docSvc.init();
  await notifSvc.init();
  if (appState.notifsEnabled) {
    await notifSvc.scheduleDailyReminder(enabled: true);
  }
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appState),
        ChangeNotifierProvider.value(value: purchase),
        ChangeNotifierProvider.value(value: docSvc),
        Provider.value(value: dbSvc),
        Provider.value(value: sigSvc),
        Provider.value(value: SigningEngine()),
      ],
      child: const SignForgeApp(),
    ),
  );
}

class SignForgeApp extends StatelessWidget {
  const SignForgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<AppState>().themeMode;
    return MaterialApp.router(
      title:                   'SignForge',
      debugShowCheckedModeBanner: false,
      theme:                   AppTheme.light(),
      darkTheme:               AppTheme.dark(),
      themeMode:               themeMode,
      routerConfig:            appRouter,
    );
  }
}
