import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/services/app_state.dart';
import 'core/services/app_update_service.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/bump_card.dart';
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
import 'features/memory_book/memory_book_screen.dart';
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
          path: '/memory-book',
          pageBuilder: (_, state) =>
              _smoothPage(state, const MemoryBookScreen()),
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
    final isDark = context.isDarkMode;
    final canvas = context.inkCanvas;

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              canvas.withAlpha(0),
              canvas.withAlpha(225),
              canvas,
            ],
            stops: const [0.0, 0.52, 1.0],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                      child: Container(
                        height: 60,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: context.inkCard.withAlpha(isDark ? 235 : 242),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkBorder
                                : Colors.white.withAlpha(245),
                            width: 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (isDark ? Colors.black : AppColors.warmShadow)
                                  .withAlpha(isDark ? 120 : 28),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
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
                                label: tab.$3,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => navigationShell.goBranch(
                                    idx,
                                    initialLocation:
                                        idx == navigationShell.currentIndex,
                                  ),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    curve: Curves.easeOutCubic,
                                    height: double.infinity,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? context.inkPillBg
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          selected ? tab.$2 : tab.$1,
                                          size: 19,
                                          color: selected
                                              ? context.inkPillFg
                                              : context.inkSecondary,
                                        ),
                                        const SizedBox(height: 1.5),
                                        Text(
                                          tab.$3,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: selected
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            color: selected
                                                ? context.inkPillFg
                                                : context.inkSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                PearlAiOrb(
                  size: 56,
                  onTap: () => context.push('/ai-assistant'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
