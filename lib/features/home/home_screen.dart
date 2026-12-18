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

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int? _viewingWeek;
  int _guideTab = 0; // 0: 宝宝发育, 1: 妈妈/爸爸贴士

  static const _moodOptions = [
    '状态不错',
    '有点犯困',
    '胎动活跃',
    '腰酸背痛',
    '胃口很好',
    '轻微水肿',
  ];

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return '早安';
    if (hour < 14) return '午安';
    if (hour < 18) return '下午好';
    return '晚上好';
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(bumpAppProvider);
    final config = appState.config;
    final actualWeek = config.currentWeek.clamp(4, 40);
    final displayWeek = (_viewingWeek ?? actualWeek).clamp(4, 40);
    final isViewingCurrent = displayWeek == actualWeek;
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
    }).length;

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
            padding: EdgeInsets.fromLTRB(gutter, 10, gutter, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 顶部栏：问候 + 隐私安全的设置按钮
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
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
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
                    GestureDetector(
                      onTap: () => context.push('/settings'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkCard.withAlpha(190)
                              : Colors.white.withAlpha(195),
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

                // 宝宝树风格：可翻阅孕周主成长卡（毛玻璃通透版）
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  radius: 24,
                  child: Column(
                    children: [
                      // 孕周切换条
                      Row(
                        children: [
                          _CircleNavBtn(
                            icon: CupertinoIcons.chevron_left,
                            onTap: displayWeek > 4
                                ? () => setState(() => _viewingWeek = displayWeek - 1)
                                : null,
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      isViewingCurrent
                                          ? '孕 ${config.currentWeek} 周 + ${config.currentDayRemainder} 天'
                                          : '预览 · 孕 $displayWeek 周',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (!isViewingCurrent) ...[
                                      const SizedBox(width: 6),
                                      GestureDetector(
                                        onTap: () => setState(() => _viewingWeek = null),
                                        child: const StatusPill(
                                          text: '回本周',
                                          textColor: AppColors.primaryCoral,
                                          bgColor: AppColors.primarySoft,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '第 ${config.gestationalDays} 天 · 距预产期还有 ${config.daysRemaining} 天',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _CircleNavBtn(
                            icon: CupertinoIcons.chevron_right,
                            onTap: displayWeek < 40
                                ? () => setState(() => _viewingWeek = displayWeek + 1)
                                : null,
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // 核心发育数据 + 右侧纤细进度环
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                StatusPill(
                                  text: '像${milestone.sizeName}一样大',
                                  textColor: AppColors.primaryCoral,
                                  bgColor: AppColors.primarySoft,
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 14,
                                  runSpacing: 6,
                                  children: [
                                    _MiniStat(label: '身长', value: milestone.lengthText),
                                    _MiniStat(label: '体重', value: milestone.weightText),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 72,
                            height: 72,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CustomPaint(
                                  size: const Size(72, 72),
                                  painter: _CompactRingPainter(
                                    progress: (displayWeek / 40.0).clamp(0.05, 1.0),
                                    isDark: isDark,
                                  ),
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${((displayWeek / 40.0) * 100).round()}%',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                    const Text(
                                      '孕期',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // 宝宝发育 / 妈妈贴士 双标签切换
                      SoftSegmentedSwitch<int>(
                        items: [
                          const (0, '宝宝发育'),
                          (1, isDad ? '准爸爸贴士' : '本周贴士'),
                        ],
                        selected: _guideTab,
                        onChanged: (v) => setState(() => _guideTab = v),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _guideTab == 0 ? milestone.babyNote : milestone.dadTip,
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 唯一一排 4 个高频工具入口（无重复三联卡、无重复搜索条）
                GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
                  radius: 22,
                  child: Row(
                    children: [
                      Expanded(
                        child: _HomeToolIcon(
                          icon: CupertinoIcons.search,
                          label: '能不能吃',
                          gradient: const [Color(0xFFFFA57A), Color(0xFFE87A5D)],
                          onTap: () => context.push('/food-guide'),
                        ),
                      ),
                      Expanded(
                        child: _HomeToolIcon(
                          icon: CupertinoIcons.hand_draw,
                          label: '数胎动',
                          badge: todayKicks > 0 ? '$todayKicks' : null,
                          gradient: const [Color(0xFFFF8BA7), Color(0xFFEA6B8B)],
                          onTap: () => context.push('/tools/kicks'),
                        ),
                      ),
                      Expanded(
                        child: _HomeToolIcon(
                          icon: CupertinoIcons.timer,
                          label: '记宫缩',
                          gradient: const [Color(0xFFF6C270), Color(0xFFE09F46)],
                          onTap: () => context.push('/tools/contractions'),
                        ),
                      ),
                      Expanded(
                        child: _HomeToolIcon(
                          icon: CupertinoIcons.sparkles,
                          label: 'AI 助手',
                          gradient: const [Color(0xFF8EA8FF), Color(0xFF5D8BF4)],
                          onTap: () => context.push('/ai-assistant'),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 美柚风格：今日记录流（状态症状 + 小满打卡合一）
                GlassCard(
                  padding: const EdgeInsets.all(15),
                  radius: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '今日状态',
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            appState.todayMoods.isEmpty
                                ? '点击记录感受'
                                : '已选 ${appState.todayMoods.length} 项',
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
                          return GestureDetector(
                            onTap: () =>
                                ref.read(bumpAppProvider.notifier).toggleMood(mood),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5.5),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primaryCoral.withAlpha(isDark ? 55 : 24)
                                    : (isDark
                                        ? Colors.white.withAlpha(10)
                                        : Colors.white.withAlpha(165)),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primaryCoral.withAlpha(160)
                                      : (isDark
                                          ? Colors.white.withAlpha(20)
                                          : const Color(0xFF1B1C22).withAlpha(16)),
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                mood,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight:
                                      selected ? FontWeight.w600 : FontWeight.w500,
                                  color: selected
                                      ? AppColors.primaryCoral
                                      : (isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.textSecondary),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '今日小满打卡',
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '$completedHabits / $totalHabits',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.sageGreen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: appState.todayHabits.entries.map((entry) {
                          final done = entry.value;
                          return GestureDetector(
                            onTap: () =>
                                ref.read(bumpAppProvider.notifier).toggleHabit(entry.key),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5.5),
                              decoration: BoxDecoration(
                                color: done
                                    ? AppColors.sageGreen.withAlpha(isDark ? 50 : 24)
                                    : (isDark
                                        ? Colors.white.withAlpha(10)
                                        : Colors.white.withAlpha(165)),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: done
                                      ? AppColors.sageGreen.withAlpha(150)
                                      : (isDark
                                          ? Colors.white.withAlpha(20)
                                          : const Color(0xFF1B1C22).withAlpha(16)),
                                  width: 0.8,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    done
                                        ? CupertinoIcons.checkmark_circle_fill
                                        : CupertinoIcons.circle,
                                    size: 13,
                                    color: done
                                        ? AppColors.sageGreen
                                        : AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    entry.key,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight:
                                          done ? FontWeight.w600 : FontWeight.w500,
                                      color: done
                                          ? AppColors.sageGreen
                                          : (isDark
                                              ? AppColors.darkTextPrimary
                                              : AppColors.textPrimary),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                if (nextCheckup != null) ...[
                  const SizedBox(height: 12),
                  GlassCard(
                    onTap: () => context.push('/checkups/${nextCheckup.id}'),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    radius: 18,
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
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
                            crossAxisAlignment: CrossAxisAlignment.start,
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
      ),
    );
  }
}

class _CircleNavBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _CircleNavBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: onTap == null
              ? Colors.transparent
              : AppColors.primarySoft.withAlpha(160),
        ),
        child: Icon(
          icon,
          size: 15,
          color: onTap == null ? AppColors.textMuted.withAlpha(80) : AppColors.primaryCoral,
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _HomeToolIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? badge;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _HomeToolIcon({
    required this.icon,
    required this.label,
    this.badge,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: gradient.last.withAlpha(55),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, size: 19, color: Colors.white),
              ),
              if (badge != null)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.textPrimary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _CompactRingPainter extends CustomPainter {
  final double progress;
  final bool isDark;
  _CompactRingPainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = isDark ? Colors.white.withAlpha(24) : AppColors.surfaceTint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );

    final sweep = 2 * math.pi * progress.clamp(0.03, 1.0);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..shader = const SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: 3 * math.pi / 2,
          colors: [
            Color(0xFFFF8BA7),
            Color(0xFFB596FF),
            Color(0xFF7CA7FF),
            Color(0xFFFF8BA7),
          ],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CompactRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isDark != isDark;
}
