import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/constants.dart';
import '../../features/diagnosis/presentation/diagnosis_screen.dart';
import '../../features/diagnosis/presentation/camera_screen.dart';
import '../../features/diagnosis/presentation/diagnosis_result_screen.dart';
import '../../features/advisory/presentation/advisory_screen.dart';
import '../../features/advisory/presentation/dosage_calculator_screen.dart';
import '../../features/history/presentation/history_screen.dart';
import '../../features/heatmap/presentation/heatmap_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/settings/presentation/privacy_consent_screen.dart';
import '../../features/settings/presentation/privacy_policy_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/weather_advisory/presentation/weather_advisory_screen.dart';
import '../../data/models/diagnosis_result.dart';
import '../../data/models/remedy.dart';
import '../../data/local/local_database.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final localDb = ref.watch(localDatabaseProvider);
  final hasOnboarded = localDb.getSetting('onboarding_completed') ?? false;

  return GoRouter(
    initialLocation: hasOnboarded ? '/' : '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return MainShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const DiagnosisScreen(),
          ),
          GoRoute(
            path: '/history',
            builder: (context, state) => const HistoryScreen(),
          ),
          GoRoute(
            path: '/heatmap',
            builder: (context, state) => const HeatmapScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/camera',
        builder: (context, state) => const CameraScreen(),
      ),
      GoRoute(
        path: '/diagnosis/result',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return DiagnosisResultScreen(
            imageBytes: extra?['imageBytes'],
            cropType: extra?['cropType'] ?? 'tomato',
          );
        },
      ),
      GoRoute(
        path: '/diagnosis/advisory',
        builder: (context, state) {
          final result = state.extra as DiagnosisResult;
          return AdvisoryScreen(diagnosisResult: result);
        },
      ),
      GoRoute(
        path: '/diagnosis/advisory/dosage',
        builder: (context, state) {
          final remedy = state.extra as Remedy;
          return DosageCalculatorScreen(remedy: remedy);
        },
      ),
      GoRoute(
        path: '/settings/privacy',
        builder: (context, state) => const PrivacyConsentScreen(),
      ),
      GoRoute(
        path: '/settings/privacy-policy',
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: '/weather-advisory',
        builder: (context, state) => const WeatherAdvisoryScreen(),
      ),
    ],
  );
});

class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(context),
        onDestinationSelected: (index) => _onItemTapped(index, context),
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primary.withOpacity(0.1),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.camera_alt_outlined),
            selectedIcon: Icon(Icons.camera_alt, color: AppColors.primary),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history, color: AppColors.primary),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map, color: AppColors.primary),
            label: 'Heatmap',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings, color: AppColors.primary),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location == '/') return 0;
    if (location.startsWith('/history')) return 1;
    if (location.startsWith('/heatmap')) return 2;
    if (location.startsWith('/settings')) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/history');
        break;
      case 2:
        context.go('/heatmap');
        break;
      case 3:
        context.go('/settings');
        break;
    }
  }
}
