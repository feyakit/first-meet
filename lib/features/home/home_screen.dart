import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/pregnancy_data.dart';
import '../../core/models/models.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bump_card.dart';
import '../../core/widgets/motion_widgets.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int? _viewingWeek;
  int _slideDirection = 1; // 1 = forward, -1 = backward
  int _guideTab = 0; // 0: 宝宝发育, 1: 本周贴士

  static const _moodOptions = [
    '状态不错',
    '有点犯困',
    '胎动活跃',
    '腰酸背痛',
    '胃口很好',
  ];

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return '早安';
    if (hour < 14) return '午安';
    if (hour < 18) return '下午好';
    return '晚上好';
  }

  void _changeWeek(int nextWeek, int currentDisplay) {
    setState(() {
      _slideDirection = nextWeek >= currentDisplay ? 1 : -1;
      _viewingWeek = nextWeek;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(bumpAppProvider);
    final config = appState.config;
    final actualWeek = config.currentWeek.clamp(4, 40);
    final displayWeek = (_viewingWeek ?? actualWeek).clamp(4, 40);
    final isViewingCurrent = displayWeek == actualWeek;
    final displayDaysRemaining = isViewingCurrent
        ? config.daysRemaining
        : ((40 - displayWeek) * 7).clamp(0, 280);
    final milestone = PregnancyData.milestoneForWeek(displayWeek);
    final isDad = config.role == 'dad';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final upcomingCheckups =
        appState.checkups.where((c) => !c.isCompleted).toList();
    final futureCheckups = upcomingCheckups
        .where((c) => c.weekNumber >= config.currentWeek)
        .toList();
    final CheckupItem? nextCheckup = futureCheckups.isNotEmpty
        ? futureCheckups.first
        : (upcomingCheckups.isNotEmpty ? upcomingCheckups.first : null);

    final todayKicks = appState.kickSessions.where((s) {
      final now = DateTime.now();
      return s.startTime.year == now.year &&
          s.startTime.month == now.month &&
          s.startTime.day == now.day;
    }).fold<int>(0, (sum, s) => sum + s.effectiveCount);

    final completedHabits = appState.todayHabits.values.where((v) => v).length;
    final totalHabits = appState.todayHabits.length;

    int? daysUntilCheckup;
    if (nextCheckup?.scheduledDate != null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final target = DateTime(
        nextCheckup!.scheduledDate!.year,
        nextCheckup.scheduledDate!.month,
        nextCheckup.scheduledDate!.day,
      );
      daysUntilCheckup = target.difference(today).inDays;
    }

    final width = MediaQuery.sizeOf(context).width;
    final gutter = width < 360
        ? 12.0
        : width > 716
            ? (width - 680) / 2
            : 18.0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AmbientMeshBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(gutter, 10, gutter, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 顶部栏
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_greeting()}，${config.nickname}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            '小满孕记 · 预产期 ${DateFormat('yyyy.MM.dd').format(config.dueDate)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SpringTap(
                      onTap: () => context.push('/settings'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkCard.withAlpha(190)
                              : Colors.white.withAlpha(200),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withAlpha(isDark ? 28 : 235),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              CupertinoIcons.gear_alt,
                              size: 14,
                              color: isDad
                                  ? AppColors.hazeBlue
                                  : AppColors.primaryCoral,
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              '设置',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // 1) 艺术感渐变光晕主视觉卡（带弧形光带 + 方向滑动切换孕周 + 缓动扫过环）
                FadeSlideIn(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFFF8BA7),
                            Color(0xFFE683B3),
                            Color(0xFF939BFF),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryCoral.withAlpha(65),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // 层次光圈装饰
                          Positioned(
                            right: -36,
                            top: -36,
                            child: Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withAlpha(32),
                                  width: 22,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: -24,
                            bottom: -44,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withAlpha(18),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                // 孕周切换顶条
                                Row(
                                  children: [
                                    _HeroArrowBtn(
                                      icon: CupertinoIcons.chevron_left,
                                      onTap: displayWeek > 4
                                          ? () => _changeWeek(
                                              displayWeek - 1, displayWeek)
                                          : null,
                                    ),
                                    Expanded(
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            isViewingCurrent
                                                ? '孕 ${config.currentWeek} 周 + ${config.currentDayRemainder} 天'
                                                : '预览 · 孕 $displayWeek 周',
                                            style: const TextStyle(
                                              fontSize: 15.5,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                          if (!isViewingCurrent) ...[
                                            const SizedBox(width: 6),
                                            SpringTap(
                                              onTap: () => setState(
                                                  () => _viewingWeek = null),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 7,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withAlpha(55),
                                                  borderRadius:
                                                      BorderRadius.circular(999),
                                                ),
                                                child: const Text(
                                                  '回本周',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    _HeroArrowBtn(
                                      icon: CupertinoIcons.chevron_right,
                                      onTap: displayWeek < 40
                                          ? () => _changeWeek(
                                              displayWeek + 1, displayWeek)
                                          : null,
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                // 带方向滑动 + 淡入的孕周内容区
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 260),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  transitionBuilder: (child, anim) {
                                    final offset = Tween<Offset>(
                                      begin: Offset(
                                          _slideDirection * 0.12, 0),
                                      end: Offset.zero,
                                    ).animate(anim);
                                    return FadeTransition(
                                      opacity: anim,
                                      child: SlideTransition(
                                          position: offset, child: child),
                                    );
                                  },
                                  child: Row(
                                    key: ValueKey(displayWeek),
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 9,
                                                      vertical: 3),
                                              decoration: BoxDecoration(
                                                color:
                                                    Colors.white.withAlpha(46),
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                              ),
                                              child: Text(
                                                '像${milestone.sizeName}一样大',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Wrap(
                                              spacing: 14,
                                              runSpacing: 4,
                                              children: [
                                                _HeroMetric(
                                                    label: '身长',
                                                    value:
                                                        milestone.lengthText),
                                                _HeroMetric(
                                                    label: '体重',
                                                    value:
                                                        milestone.weightText),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              displayDaysRemaining == 0
                                                  ? '足月预产期，随时准备迎接宝宝'
                                                  : isViewingCurrent
                                                      ? '距见面还有 $displayDaysRemaining 天'
                                                      : '该孕周距见面约 $displayDaysRemaining 天',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color:
                                                    Colors.white.withAlpha(220),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // 缓动扫过进度环
                                      TweenAnimationBuilder<double>(
                                        tween: Tween(
                                          begin: 0,
                                          end: (displayWeek / 40.0)
                                              .clamp(0.05, 1.0),
                                        ),
                                        duration:
                                            const Duration(milliseconds: 550),
                                        curve: Curves.easeOutCubic,
                                        builder: (_, val, __) => SizedBox(
                                          width: 68,
                                          height: 68,
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              CustomPaint(
                                                size: const Size(68, 68),
                                                painter: _HeroWhiteRingPainter(
                                                    progress: val),
                                              ),
                                              Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    '${(val * 100).round()}%',
                                                    style: const TextStyle(
                                                      fontSize: 14.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Colors.white,
                                                      fontFeatures: [
                                                        FontFeature
                                                            .tabularFigures()
                                                      ],
                                                    ),
                                                  ),
                                                  Text(
                                                    '孕期',
                                                    style: TextStyle(
                                                      fontSize: 9.5,
                                                      color: Colors.white
                                                          .withAlpha(210),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 12),

                                // 磨砂玻璃发育/贴士切换条
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withAlpha(36),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          _HeroMiniTab(
                                            label: '宝宝发育',
                                            selected: _guideTab == 0,
                                            onTap: () =>
                                                setState(() => _guideTab = 0),
                                          ),
                                          const SizedBox(width: 8),
                                          _HeroMiniTab(
                                            label: isDad ? '准爸爸贴士' : '本周贴士',
                                            selected: _guideTab == 1,
                                            onTap: () =>
                                                setState(() => _guideTab = 1),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 7),
                                      AnimatedSwitcher(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        child: Align(
                                          key: ValueKey(
                                              '$displayWeek-$_guideTab'),
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            _guideTab == 0
                                                ? milestone.babyNote
                                                : milestone.dadTip,
                                            style: TextStyle(
                                              fontSize: 12,
                                              height: 1.45,
                                              color:
                                                  Colors.white.withAlpha(242),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // 2) 不对称 Bento 拼图网格（打破单调垂直堆叠！）
                FadeSlideIn(
                  delayMs: 70,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 左侧高卡：今日小满打卡（带环形小进度）
                        Expanded(
                          flex: 11,
                          child: GlassCard(
                            padding: const EdgeInsets.all(13),
                            radius: 22,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      '今日小满',
                                      style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700),
                                    ),
                                    StatusPill(
                                      text: '$completedHabits/$totalHabits',
                                      textColor: AppColors.sageGreen,
                                      bgColor: AppColors.sageSoft,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ...appState.todayHabits.entries.map((entry) {
                                  final done = entry.value;
                                  return SpringTap(
                                    onTap: () => ref
                                        .read(bumpAppProvider.notifier)
                                        .toggleHabit(entry.key),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 4),
                                      child: Row(
                                        children: [
                                          Icon(
                                            done
                                                ? CupertinoIcons
                                                    .checkmark_circle_fill
                                                : CupertinoIcons.circle,
                                            size: 15,
                                            color: done
                                                ? AppColors.sageGreen
                                                : AppColors.textMuted,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              entry.key,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: done
                                                    ? FontWeight.w600
                                                    : FontWeight.w500,
                                                decoration: done
                                                    ? TextDecoration.lineThrough
                                                    : null,
                                                color: done
                                                    ? AppColors.textMuted
                                                    : null,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // 右侧双叠微彩 Bento 卡：能不能吃 + AI 助手
                        Expanded(
                          flex: 9,
                          child: Column(
                            children: [
                              Expanded(
                                child: _BentoFeatureTile(
                                  icon: CupertinoIcons.search,
                                  title: '能不能吃',
                                  subtitle: '50+ 食物速查',
                                  gradient: const [
                                    Color(0xFFFFB085),
                                    Color(0xFFEA7D62)
                                  ],
                                  onTap: () => context.push('/food-guide'),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Expanded(
                                child: _BentoFeatureTile(
                                  icon: CupertinoIcons.sparkles,
                                  title: 'AI 助手',
                                  subtitle: '结合孕周问答',
                                  gradient: const [
                                    Color(0xFF93A8FF),
                                    Color(0xFF6384F4)
                                  ],
                                  onTap: () => context.push('/ai-assistant'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // 3) 高频双胶囊按钮：数胎动 + 记宫缩
                FadeSlideIn(
                  delayMs: 130,
                  child: Row(
                    children: [
                      Expanded(
                        child: GlassCard(
                          onTap: () => context.push('/tools/kicks'),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          radius: 18,
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFF8BA7),
                                      Color(0xFFEA6B8B)
                                    ],
                                  ),
                                ),
                                child: const Icon(CupertinoIcons.hand_draw,
                                    size: 16, color: Colors.white),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('数胎动',
                                        style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700)),
                                    Text(
                                      '今日 $todayKicks 次',
                                      style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GlassCard(
                          onTap: () => context.push('/tools/contractions'),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          radius: 18,
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFF6C270),
                                      Color(0xFFE09F46)
                                    ],
                                  ),
                                ),
                                child: const Icon(CupertinoIcons.timer,
                                    size: 16, color: Colors.white),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('记宫缩',
                                        style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700)),
                                    Text(
                                      '5-1-1 提醒',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 4) 今日感受标签条 + 下次产检
                FadeSlideIn(
                  delayMs: 180,
                  child: GlassCard(
                    padding: const EdgeInsets.all(14),
                    radius: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('今日状态',
                                style: TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w700)),
                            Text(
                              appState.todayMoods.isEmpty
                                  ? '轻点记录'
                                  : '已记 ${appState.todayMoods.length} 项',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 7,
                          runSpacing: 7,
                          children: _moodOptions.map((mood) {
                            final selected = appState.todayMoods.contains(mood);
                            return SpringTap(
                              onTap: () => ref
                                  .read(bumpAppProvider.notifier)
                                  .toggleMood(mood),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.primaryCoral
                                          .withAlpha(isDark ? 55 : 24)
                                      : (isDark
                                          ? Colors.white.withAlpha(10)
                                          : Colors.white.withAlpha(170)),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.primaryCoral.withAlpha(160)
                                        : AppColors.borderWarm,
                                    width: 0.8,
                                  ),
                                ),
                                child: Text(
                                  mood,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: selected
                                        ? AppColors.primaryCoral
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        if (nextCheckup != null) ...[
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 11),
                            child: Divider(height: 1),
                          ),
                          SpringTap(
                            onTap: () =>
                                context.push('/checkups/${nextCheckup.id}'),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySoft,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${nextCheckup.weekNumber}周',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryCoral,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '下次产检${daysUntilCheckup != null ? (daysUntilCheckup <= 0 ? ' · 就在近期' : ' · $daysUntilCheckup 天后') : ''}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.primaryCoral,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        nextCheckup.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(CupertinoIcons.chevron_right,
                                    size: 14, color: AppColors.textMuted),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroArrowBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _HeroArrowBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return SpringTap(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: onTap == null ? Colors.transparent : Colors.white.withAlpha(42),
        ),
        child: Icon(
          icon,
          size: 14,
          color: onTap == null ? Colors.white.withAlpha(70) : Colors.white,
        ),
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final String label;
  final String value;
  const _HeroMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontSize: 10, color: Colors.white.withAlpha(200))),
        Text(value,
            style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Colors.white)),
      ],
    );
  }
}

class _HeroMiniTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _HeroMiniTab(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SpringTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withAlpha(32),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.primaryCoral : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _BentoFeatureTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _BentoFeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SpringTap(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradient.last.withAlpha(55),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(52),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 16, color: Colors.white),
            ),
            const SizedBox(height: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: Colors.white.withAlpha(220),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroWhiteRingPainter extends CustomPainter {
  final double progress;
  _HeroWhiteRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withAlpha(55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5,
    );

    final sweep = 2 * math.pi * progress.clamp(0.03, 1.0);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _HeroWhiteRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
