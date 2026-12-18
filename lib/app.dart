import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/services/app_state.dart';
import 'core/theme/app_theme.dart';
import 'features/ai_assistant/ai_assistant_screen.dart';
import 'features/checklist/checklist_and_diary_screen.dart';
import 'features/checkups/checkup_detail_screen.dart';
import 'features/checkups/checkups_screen.dart';
import 'features/contraction_timer/contraction_timer_screen.dart';
import 'features/health_metrics/health_metrics_screen.dart';
import 'features/home/home_screen.dart';
import 'features/kick_counter/kick_counter_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/tools/tools_hub_screen.dart';

class XiaoManApp extends ConsumerWidget {
  const XiaoManApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(bumpAppProvider);

    if (!appState.loaded) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final router = GoRouter(
      initialLocation: appState.config.isInitialized ? '/home' : '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (_, __) => const OnboardingScreen(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return _MainScaffold(navigationShell: navigationShell);
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (_, __) => const HomeScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/tools',
                  builder: (_, __) => const ToolsHubScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/checkups',
                  builder: (_, __) => const CheckupsScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/checklist',
                  builder: (_, __) => const ChecklistAndDiaryScreen(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/tools/kicks',
          builder: (_, __) => const KickCounterScreen(),
        ),
        GoRoute(
          path: '/tools/contractions',
          builder: (_, __) => const ContractionTimerScreen(),
        ),
        GoRoute(
          path: '/tools/metrics',
          builder: (_, __) => const HealthMetricsScreen(),
        ),
        GoRoute(
          path: '/checkups/:id',
          builder: (_, state) => CheckupDetailScreen(
            checkupId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/ai-assistant',
          builder: (_, __) => const AiAssistantScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (_, __) => const SettingsScreen(),
        ),
      ],
    );

    return MaterialApp.router(
      title: '小满孕记',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: appState.config.darkMode ? ThemeMode.dark : ThemeMode.light,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('zh', 'CN'),
        Locale('en', 'US'),
      ],
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final clamped = media.textScaler.scale(1.0).clamp(0.85, 1.0);
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(clamped)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      routerConfig: router,
    );
  }
}

class _MainScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const _MainScaffold({required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        height: 64,
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (idx) => navigationShell.goBranch(
          idx,
          initialLocation: idx == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.wb_sunny_outlined),
            selectedIcon: Icon(Icons.wb_sunny_rounded, color: AppColors.primaryCoral),
            label: '今天',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline_rounded),
            selectedIcon: Icon(Icons.favorite_rounded, color: AppColors.primaryCoral),
            label: '记录',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note_rounded, color: AppColors.primaryCoral),
            label: '产检',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_rounded),
            selectedIcon: Icon(Icons.checklist_rtl_rounded, color: AppColors.primaryCoral),
            label: '清单',
          ),
        ],
      ),
    );
  }
}
