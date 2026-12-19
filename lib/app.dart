import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/services/app_state.dart';
import 'core/services/app_update_service.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/update_dialog.dart';
import 'features/ai_assistant/ai_assistant_screen.dart';
import 'features/checklist/checklist_and_diary_screen.dart';
import 'features/checkups/checkup_detail_screen.dart';
import 'features/checkups/checkups_screen.dart';
import 'features/contraction_timer/contraction_timer_screen.dart';
import 'features/emergency/emergency_card_screen.dart';
import 'features/food_guide/food_guide_screen.dart';
import 'features/health_metrics/health_metrics_screen.dart';
import 'features/home/home_screen.dart';
import 'features/kick_counter/kick_counter_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/tools/tools_hub_screen.dart';

CustomTransitionPage<void> _smoothPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.06, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class XiaoManApp extends ConsumerStatefulWidget {
  const XiaoManApp({super.key});

  @override
  ConsumerState<XiaoManApp> createState() => _XiaoManAppState();
}

class _XiaoManAppState extends ConsumerState<XiaoManApp> {
  GoRouter? _router;

  GoRouter _ensureRouter(bool isInitialized) {
    return _router ??= GoRouter(
      initialLocation: isInitialized ? '/home' : '/onboarding',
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
                  path: '/profile',
                  builder: (_, __) => const ProfileScreen(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/checklist-detail',
          pageBuilder: (_, state) => _smoothPage(
            state,
            ChecklistAndDiaryScreen(
              initialTab:
                  int.tryParse(state.uri.queryParameters['tab'] ?? '0') ?? 0,
            ),
          ),
        ),
        GoRoute(
          path: '/tools/kicks',
          pageBuilder: (_, state) =>
              _smoothPage(state, const KickCounterScreen()),
        ),
        GoRoute(
          path: '/tools/contractions',
          pageBuilder: (_, state) =>
              _smoothPage(state, const ContractionTimerScreen()),
        ),
        GoRoute(
          path: '/tools/metrics',
          pageBuilder: (_, state) =>
              _smoothPage(state, const HealthMetricsScreen()),
        ),
        GoRoute(
          path: '/checkups/:id',
          pageBuilder: (_, state) => _smoothPage(
            state,
            CheckupDetailScreen(
              checkupId: state.pathParameters['id']!,
            ),
          ),
        ),
        GoRoute(
          path: '/ai-assistant',
          pageBuilder: (_, state) =>
              _smoothPage(state, const AiAssistantScreen()),
        ),
        GoRoute(
          path: '/food-guide',
          pageBuilder: (_, state) =>
              _smoothPage(state, const FoodGuideScreen()),
        ),
        GoRoute(
          path: '/emergency-card',
          pageBuilder: (_, state) =>
              _smoothPage(state, const EmergencyCardScreen()),
        ),
        GoRoute(
          path: '/settings',
          pageBuilder: (_, state) => _smoothPage(state, const SettingsScreen()),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _router?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loaded = ref.watch(bumpAppProvider.select((s) => s.loaded));
    final isInitialized =
        ref.watch(bumpAppProvider.select((s) => s.config.isInitialized));
    final darkMode =
        ref.watch(bumpAppProvider.select((s) => s.config.darkMode));

    if (!loaded) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final router = _ensureRouter(isInitialized);

    return MaterialApp.router(
      title: '小满孕记',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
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

class _MainScaffold extends StatefulWidget {
  final StatefulNavigationShell navigationShell;
  const _MainScaffold({required this.navigationShell});

  @override
  State<_MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<_MainScaffold> {
  static const _tabs = [
    (CupertinoIcons.sun_max, CupertinoIcons.sun_max_fill, '孕期'),
    (CupertinoIcons.waveform_path_ecg, CupertinoIcons.waveform_path_ecg, '记录'),
    (CupertinoIcons.calendar, CupertinoIcons.calendar_today, '产检'),
    (CupertinoIcons.person, CupertinoIcons.person_fill, '我的'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkUpdateSilently();
    });
  }

  Future<void> _checkUpdateSilently() async {
    if (!AppUpdateService.shouldRunAutoCheck) return;
    try {
      final info = await AppUpdateService.checkForUpdate();
      if (!mounted || !info.hasUpdate) return;
      await showAppUpdateDialog(context, info);
    } catch (_) {
      // Silent startup check: ignore network/API errors
    }
  }

  @override
  Widget build(BuildContext context) {
    final navigationShell = widget.navigationShell;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkCard.withAlpha(200)
                      : Colors.white.withAlpha(205),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withAlpha(26)
                        : Colors.white.withAlpha(240),
                    width: 1.1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                          const Color(0xFF3E4263).withAlpha(isDark ? 60 : 24),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: List.generate(_tabs.length, (idx) {
                    final selected = navigationShell.currentIndex == idx;
                    final tab = _tabs[idx];
                    return Expanded(
                        child: Semantics(
                      selected: selected,
                      button: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => navigationShell.goBranch(
                          idx,
                          initialLocation: idx == navigationShell.currentIndex,
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(
                              horizontal: 2, vertical: 5),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primaryCoral
                                    .withAlpha(isDark ? 45 : 24)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                selected ? tab.$2 : tab.$1,
                                size: 22,
                                color: selected
                                    ? AppColors.primaryCoral
                                    : isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.textSecondary,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                tab.$3,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? AppColors.primaryCoral
                                      : isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ));
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
