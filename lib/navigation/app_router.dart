import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/common/app_state.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/signatures/signature_profiles_screen.dart';
import '../screens/paywall/paywall_screen.dart';
import '../screens/document_detail/document_detail_screen.dart';
import '../shared/main_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final onb = context.read<AppState>().onboardingDone;
    if (!onb && state.matchedLocation != '/onboarding') return '/onboarding';
    return null;
  },
  routes: [
    GoRoute(
      path:    '/onboarding',
      builder: (_, _) => const OnboardingScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/',            builder: (_, _) => const HomeScreen()),
        GoRoute(path: '/signatures',  builder: (_, _) => const SignatureProfilesScreen()),
        GoRoute(path: '/settings',    builder: (_, _) => const SettingsScreen()),
      ],
    ),
    GoRoute(
      path:    '/paywall',
      builder: (_, _) => const PaywallScreen(),
    ),
    GoRoute(
      path:    '/document/:id',
      builder: (_, state) => DocumentDetailScreen(
        docId: state.pathParameters['id']!,
      ),
    ),
  ],
);
