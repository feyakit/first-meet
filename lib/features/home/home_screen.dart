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

    final upcomingCheckups = appState.checkups.where((c) => !c.isCompleted).toList();
    final futureCheckups =
        upcomingCheckups.where((c) => c.weekNumber >= config.currentWeek).toList();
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

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AmbientMeshBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 顶部极简通透状态栏
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_greeting()}，${config.nickname}',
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
                    GestureDetector(
                      onTap: () => context.push('/settings'),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withAlpha(18)
                                  : Colors.white.withAlpha(175),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withAlpha(isDark ? 30 : 230),
                                width: 0.9,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  CupertinoIcons.arrow_2_circlepath,
                                  size: 13,
                                  color: isDad ? AppColors.hazeBlue : AppColors.primaryCoral,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  config.inviteCode,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // 开放式呼吸感主视觉（无沉重方块，悬浮于弥散光晕之上）
                SizedBox(
                  width: 196,
                  height: 196,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // 内部柔雾毛玻璃圆盘
                      ClipOval(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                          child: Container(
                            width: 168,
                            height: 168,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDark
                                  ? AppColors.darkCard.withAlpha(150)
                                  : Colors.white.withAlpha(165),
                              border: Border.all(
                                color: Colors.white.withAlpha(isDark ? 25 : 230),
                                width: 1.2,
                              ),
                              boxShadow: isDark
                                  ? null
                                  : [
                                      BoxShadow(
                                        color: AppColors.primaryCoral.withAlpha(26),
                                        blurRadius: 32,
                                        spreadRadius: 2,
                                      ),
                                    ],
                            ),
                          ),
                        ),
                      ),
                      // 自定义发光渐变轨道环
                      CustomPaint(
                        size: const Size(192, 192),
                        painter: _OrbitalProgressPainter(
                          progress: config.progress,
                          isDark: isDark,
                        ),
                      ),
                      // 中央轻盈排版数字
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '第 ${config.gestationalDays} 天',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 1.0,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '${config.currentWeek}',
                                style: const TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.w300,
                                  height: 1.05,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '周+${config.currentDayRemainder}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2.5),
                            decoration: BoxDecoration(
                              color: AppColors.primaryCoral.withAlpha(isDark ? 45 : 22),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '还有 ${config.daysRemaining} 天见面',
                              style: const TextStyle(
                                fontSize: 10.5,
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

                const SizedBox(height: 14),

                // 轻盈宝宝大小与小满物语（无边框居中呼吸排版）
                Text(
                  '约${milestone.sizeName}大小  ·  ${milestone.lengthText}  ·  ${milestone.weightText}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    milestone.babyNote,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.45,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // 一体化毛玻璃主面板（收拢快捷工具 + 下次产检 + 今日打卡，告别碎片化堆砌）
                GlassCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  radius: 26,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1) 四宫格 iOS Cupertino 纤细图标入口
                      Row(
                        children: [
                          Expanded(
                            child: _GlassToolButton(
                              icon: CupertinoIcons.hand_draw,
                              label: '数胎动',
                              badge: todayKicks > 0 ? '$todayKicks' : null,
                              gradient: const [Color(0xFFFF8BA7), Color(0xFFEA6B8B)],
                              onTap: () => context.push('/tools/kicks'),
                            ),
                          ),
                          Expanded(
                            child: _GlassToolButton(
                              icon: CupertinoIcons.timer,
                              label: '记宫缩',
                              gradient: const [Color(0xFFF6C270), Color(0xFFE09F46)],
                              onTap: () => context.push('/tools/contractions'),
                            ),
                          ),
                          Expanded(
                            child: _GlassToolButton(
                              icon: CupertinoIcons.waveform_path_ecg,
                              label: '体征曲线',
                              gradient: const [Color(0xFF6AD0A8), Color(0xFF42A883)],
                              onTap: () => context.push('/tools/metrics'),
                            ),
                          ),
                          Expanded(
                            child: _GlassToolButton(
                              icon: CupertinoIcons.sparkles,
                              label: 'AI 助手',
                              gradient: const [Color(0xFF8EA8FF), Color(0xFF5D8BF4)],
                              onTap: () => context.push('/ai-assistant'),
                            ),
                          ),
                        ],
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Divider(
                          height: 1,
                          color: isDark
                              ? Colors.white.withAlpha(18)
                              : const Color(0xFF1B1C22).withAlpha(14),
                        ),
                      ),

                      // 2) 下次产检（一体化嵌入，不再单独起卡片）
                      if (nextCheckup != null)
                        InkWell(
                          onTap: () => context.push('/checkups/${nextCheckup.id}'),
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySoft.withAlpha(isDark ? 35 : 220),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${nextCheckup.weekNumber}周',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryCoral,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Text(
                                            '下次产检',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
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
                                      const SizedBox(height: 2),
                                      Text(
                                        nextCheckup.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  CupertinoIcons.chevron_right,
                                  size: 15,
                                  color: AppColors.textMuted,
                                ),
                              ],
                            ),
                          ),
                        ),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Divider(
                          height: 1,
                          color: isDark
                              ? Colors.white.withAlpha(18)
                              : const Color(0xFF1B1C22).withAlpha(14),
                        ),
                      ),

                      // 3) 准爸爸贴士 或 今日小满打卡
                      if (isDad)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              CupertinoIcons.lightbulb,
                              size: 18,
                              color: AppColors.hazeBlue,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                milestone.dadTip,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  height: 1.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        )
                      else ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              '今日小满打卡',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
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
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: appState.todayHabits.entries.map((entry) {
                            final done = entry.value;
                            return GestureDetector(
                              onTap: () =>
                                  ref.read(bumpAppProvider.notifier).toggleHabit(entry.key),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 11, vertical: 6.5),
                                decoration: BoxDecoration(
                                  color: done
                                      ? AppColors.sageGreen.withAlpha(isDark ? 50 : 28)
                                      : (isDark
                                          ? Colors.white.withAlpha(10)
                                          : Colors.white.withAlpha(170)),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: done
                                        ? AppColors.sageGreen.withAlpha(150)
                                        : (isDark
                                            ? Colors.white.withAlpha(20)
                                            : const Color(0xFF1B1C22).withAlpha(18)),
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
                                      size: 13.5,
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
                width: 44,
                height: 44,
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
                      color: gradient.last.withAlpha(65),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(icon, size: 20, color: Colors.white),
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
          const SizedBox(height: 7),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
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
    final radius = size.width / 2 - 6;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // 底层极细玻璃轨道
    final trackPaint = Paint()
      ..color = isDark
          ? Colors.white.withAlpha(22)
          : Colors.white.withAlpha(190)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5;
    canvas.drawCircle(center, radius, trackPaint);

    // 发光渐变进度弧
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
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, sweep, false, arcPaint);

    // 轨道终点发光珍珠点
    final angle = -math.pi / 2 + sweep;
    final dotCenter = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    canvas.drawCircle(
      dotCenter,
      6.5,
      Paint()..color = const Color(0xFFFF8BA7).withAlpha(90),
    );
    canvas.drawCircle(
      dotCenter,
      4.0,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitalProgressPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isDark != isDark;
}
