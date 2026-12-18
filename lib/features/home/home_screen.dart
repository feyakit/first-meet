import 'dart:math' as math;
import 'dart:ui';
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

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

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
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(bumpAppProvider);
    final config = appState.config;
    final milestone = PregnancyData.milestoneForWeek(config.currentWeek);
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

    final weights =
        appState.healthMetrics.where((m) => m.metricType == 'weight').toList();
    final latestWeightStr = weights.isEmpty
        ? (config.preWeightKg != null
            ? '${config.preWeightKg!.toStringAsFixed(1)}kg'
            : '--')
        : '${weights.first.valuePrimary.toStringAsFixed(1)}kg';

    final bagChecked = appState.checklist.where((e) => e.isChecked).length;
    final bagTotal = appState.checklist.length;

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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 顶部通透状态栏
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
                              fontWeight: FontWeight.w600,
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
                    TextButton.icon(
                      onPressed: () => context.push('/settings'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(72, 48),
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .surface
                            .withAlpha(170),
                        foregroundColor:
                            Theme.of(context).colorScheme.onSurface,
                      ),
                      icon: const Icon(CupertinoIcons.gear, size: 18),
                      label: const Text('设置'),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // 开放式发光轨道主视觉（比例精调，紧凑不空荡）
                SizedBox(
                  width: 174,
                  height: 174,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      ClipOval(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                          child: Container(
                            width: 156,
                            height: 156,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDark
                                  ? AppColors.darkCard.withAlpha(150)
                                  : Colors.white.withAlpha(170),
                              border: Border.all(
                                color:
                                    Colors.white.withAlpha(isDark ? 25 : 230),
                                width: 1.1,
                              ),
                              boxShadow: isDark
                                  ? null
                                  : [
                                      BoxShadow(
                                        color: AppColors.primaryCoral
                                            .withAlpha(24),
                                        blurRadius: 28,
                                        spreadRadius: 2,
                                      ),
                                    ],
                            ),
                          ),
                        ),
                      ),
                      CustomPaint(
                        size: const Size(172, 172),
                        painter: _OrbitalProgressPainter(
                          progress: config.progress,
                          isDark: isDark,
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '第 ${config.gestationalDays} 天',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.8,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '${config.currentWeek}',
                                style: const TextStyle(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w300,
                                  height: 1.05,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '周+${config.currentDayRemainder}',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primaryCoral
                                  .withAlpha(isDark ? 45 : 22),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '还有 ${config.daysRemaining} 天见面',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryCoral,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),
                Text(
                  '约${milestone.sizeName}大小  ·  ${milestone.lengthText}  ·  ${milestone.weightText}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  milestone.babyNote,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 14),

                // 常用工具
                GlassCard(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                  radius: 24,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _GlassToolButton(
                              icon: CupertinoIcons.hand_draw,
                              label: '数胎动',
                              badge: todayKicks > 0 ? '$todayKicks' : null,
                              gradient: const [
                                Color(0xFFFF8BA7),
                                Color(0xFFEA6B8B)
                              ],
                              onTap: () => context.push('/tools/kicks'),
                            ),
                          ),
                          Expanded(
                            child: _GlassToolButton(
                              icon: CupertinoIcons.timer,
                              label: '记宫缩',
                              gradient: const [
                                Color(0xFFF6C270),
                                Color(0xFFE09F46)
                              ],
                              onTap: () => context.push('/tools/contractions'),
                            ),
                          ),
                          Expanded(
                            child: _GlassToolButton(
                              icon: CupertinoIcons.waveform_path_ecg,
                              label: '体征曲线',
                              gradient: const [
                                Color(0xFF6AD0A8),
                                Color(0xFF42A883)
                              ],
                              onTap: () => context.push('/tools/metrics'),
                            ),
                          ),
                          Expanded(
                            child: _GlassToolButton(
                              icon: CupertinoIcons.sparkles,
                              label: 'AI 助手',
                              gradient: const [
                                Color(0xFF8EA8FF),
                                Color(0xFF5D8BF4)
                              ],
                              onTap: () => context.push('/ai-assistant'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // 新增 1：今日健康数据三联毛玻璃卡
                Row(
                  children: [
                    Expanded(
                      child: _MetricMiniGlass(
                        label: '今日胎动',
                        value: '$todayKicks 次',
                        accent: AppColors.primaryCoral,
                        onTap: () => context.push('/tools/kicks'),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _MetricMiniGlass(
                        label: '当前体重',
                        value: latestWeightStr,
                        accent: AppColors.sageGreen,
                        onTap: () => context.push('/tools/metrics'),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _MetricMiniGlass(
                        label: '待产包',
                        value: '$bagChecked/$bagTotal',
                        accent: AppColors.hazeBlue,
                        onTap: () => context.go('/checklist'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // 新增 2：「能不能吃」毛玻璃搜索条
                GlassCard(
                  onTap: () => context.push('/food-guide'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  radius: 16,
                  child: const Row(
                    children: [
                      Icon(CupertinoIcons.search,
                          size: 16, color: AppColors.primaryCoral),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '孕期能不能吃？查食物',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12.5, color: AppColors.textSecondary),
                        ),
                      ),
                      StatusPill(
                        text: '速查',
                        textColor: AppColors.primaryCoral,
                        bgColor: AppColors.primarySoft,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                GlassCard(
                  padding: const EdgeInsets.all(15),
                  radius: 24,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (nextCheckup != null) ...[
                        InkWell(
                          onTap: () =>
                              context.push('/checkups/${nextCheckup.id}'),
                          borderRadius: BorderRadius.circular(12),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppColors.primarySoft
                                      .withAlpha(isDark ? 35 : 220),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Text(
                                  '${nextCheckup.weekNumber}周',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryCoral,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      children: [
                                        const Text('下次产检',
                                            style: TextStyle(
                                                fontSize: 11,
                                                color:
                                                    AppColors.textSecondary)),
                                        if (daysUntilCheckup != null) ...[
                                          const SizedBox(width: 6),
                                          Text(
                                            daysUntilCheckup <= 0
                                                ? '· 就在近期'
                                                : '· $daysUntilCheckup 天后',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.primaryCoral,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      nextCheckup.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(CupertinoIcons.chevron_right,
                                  size: 14, color: AppColors.textMuted),
                            ],
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1),
                        ),
                      ],
                      // 新增 3：今日心情与症状快记
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('今日状态与症状',
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w600)),
                          Text(
                            appState.todayMoods.isEmpty
                                ? '点击记录'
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
                          return GestureDetector(
                            onTap: () => ref
                                .read(bumpAppProvider.notifier)
                                .toggleMood(mood),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5.5),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primaryCoral
                                        .withAlpha(isDark ? 55 : 26)
                                    : (isDark
                                        ? Colors.white.withAlpha(10)
                                        : Colors.white.withAlpha(165)),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primaryCoral.withAlpha(160)
                                      : (isDark
                                          ? Colors.white.withAlpha(20)
                                          : const Color(0xFF1B1C22)
                                              .withAlpha(16)),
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

                      // 今日小满打卡 或 准爸爸贴士
                      if (isDad)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(CupertinoIcons.lightbulb,
                                size: 17, color: AppColors.hazeBlue),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                milestone.dadTip,
                                style: const TextStyle(
                                    fontSize: 12,
                                    height: 1.5,
                                    color: AppColors.textSecondary),
                              ),
                            ),
                          ],
                        )
                      else ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('今日小满打卡',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w600)),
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
                              onTap: () => ref
                                  .read(bumpAppProvider.notifier)
                                  .toggleHabit(entry.key),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5.5),
                                decoration: BoxDecoration(
                                  color: done
                                      ? AppColors.sageGreen
                                          .withAlpha(isDark ? 50 : 26)
                                      : (isDark
                                          ? Colors.white.withAlpha(10)
                                          : Colors.white.withAlpha(165)),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: done
                                        ? AppColors.sageGreen.withAlpha(150)
                                        : (isDark
                                            ? Colors.white.withAlpha(20)
                                            : const Color(0xFF1B1C22)
                                                .withAlpha(16)),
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
                                        fontWeight: done
                                            ? FontWeight.w600
                                            : FontWeight.w500,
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
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 新增 4：住院紧急联系卡快捷入口
                GlassCard(
                  onTap: () => context.push('/emergency-card'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
                  radius: 20,
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.alertSoft,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(CupertinoIcons.phone_fill,
                            size: 17, color: AppColors.alertRed),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('住院紧急联系卡',
                                style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 1),
                            Text(
                              config.hospitalName.isEmpty
                                  ? '点击填写建档医院、产科急诊与伴侣电话'
                                  : '${config.hospitalName} · 血型 ${config.bloodType.isEmpty ? "待填" : config.bloodType}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary),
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
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricMiniGlass extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  final VoidCallback onTap;

  const _MetricMiniGlass({
    required this.label,
    required this.value,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      radius: 16,
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: accent,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style:
                const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _GlassToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? badge;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _GlassToolButton({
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
                      color: gradient.last.withAlpha(60),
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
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
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _OrbitalProgressPainter extends CustomPainter {
  final double progress;
  final bool isDark;

  _OrbitalProgressPainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 5;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color =
          isDark ? Colors.white.withAlpha(22) : Colors.white.withAlpha(190)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0;
    canvas.drawCircle(center, radius, trackPaint);

    final sweep = (2 * math.pi * progress.clamp(0.02, 1.0));
    final arcPaint = Paint()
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
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, sweep, false, arcPaint);

    final angle = -math.pi / 2 + sweep;
    final dotCenter = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    canvas.drawCircle(
      dotCenter,
      6.0,
      Paint()..color = const Color(0xFFFF8BA7).withAlpha(90),
    );
    canvas.drawCircle(dotCenter, 3.6, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _OrbitalProgressPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isDark != isDark;
}
