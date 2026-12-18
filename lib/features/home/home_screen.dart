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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 顶部极简编辑部栏
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_greeting()}，${config.nickname}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '小满孕记 · 陪伴 ${config.babyNickname} 的第 ${config.gestationalDays} 天',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => context.push('/settings'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.darkCard
                            : AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppColors.darkBorder
                              : AppColors.borderWarm,
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.sync_rounded,
                            size: 13,
                            color: isDad ? AppColors.hazeBlue : AppColors.sageGreen,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            config.inviteCode,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isDad ? AppColors.hazeBlue : AppColors.sageGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 极简高级主视觉卡（哑光陶土珊瑚渐变 + 细腻同心圆装饰）
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: AppColors.heroGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryCoral.withAlpha(45),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // 柔和同心装饰光环
                      Positioned(
                        right: -28,
                        top: -28,
                        child: Container(
                          width: 130,
                          height: 130,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withAlpha(24),
                              width: 16,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '预产期  ${DateFormat('yyyy.MM.dd').format(config.dueDate)}',
                                        style: TextStyle(
                                          color: Colors.white.withAlpha(215),
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.baseline,
                                        textBaseline: TextBaseline.alphabetic,
                                        children: [
                                          Text(
                                            '${config.currentWeek}',
                                            style: const TextStyle(
                                              fontSize: 36,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                              height: 1.0,
                                            ),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            '周 ${config.currentDayRemainder} 天',
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '距离与宝宝见面还有 ${config.daysRemaining} 天',
                                        style: TextStyle(
                                          color: Colors.white.withAlpha(225),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // 纤细圆形进度环（无卡通 Emoji，纯净数字进度）
                                SizedBox(
                                  width: 66,
                                  height: 66,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      SizedBox(
                                        width: 66,
                                        height: 66,
                                        child: CircularProgressIndicator(
                                          value: config.progress,
                                          strokeWidth: 4.5,
                                          backgroundColor: Colors.white.withAlpha(45),
                                          valueColor: const AlwaysStoppedAnimation(Colors.white),
                                          strokeCap: StrokeCap.round,
                                        ),
                                      ),
                                      Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            '${(config.progress * 100).toStringAsFixed(0)}%',
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                          Text(
                                            '已走过',
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              color: Colors.white.withAlpha(210),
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
                            // 小满物语半透明信息条
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(32),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withAlpha(42),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.spa_outlined,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '约${milestone.sizeName}大小 · ${milestone.lengthText} · ${milestone.weightText}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          milestone.babyNote,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.white.withAlpha(225),
                                            fontSize: 11,
                                            height: 1.35,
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 极简矢量四宫格快捷入口（零 Emoji）
              BumpCard(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: _VectorToolTile(
                        icon: Icons.touch_app_outlined,
                        label: '数胎动',
                        badge: todayKicks > 0 ? '$todayKicks次' : null,
                        iconColor: AppColors.primaryCoral,
                        bgColor: AppColors.primarySoft,
                        onTap: () => context.push('/tools/kicks'),
                      ),
                    ),
                    Expanded(
                      child: _VectorToolTile(
                        icon: Icons.timer_outlined,
                        label: '记宫缩',
                        iconColor: AppColors.wheatGold,
                        bgColor: AppColors.wheatSoft,
                        onTap: () => context.push('/tools/contractions'),
                      ),
                    ),
                    Expanded(
                      child: _VectorToolTile(
                        icon: Icons.show_chart_rounded,
                        label: '体征曲线',
                        iconColor: AppColors.sageGreen,
                        bgColor: AppColors.sageSoft,
                        onTap: () => context.push('/tools/metrics'),
                      ),
                    ),
                    Expanded(
                      child: _VectorToolTile(
                        icon: Icons.auto_awesome_outlined,
                        label: 'AI 助手',
                        iconColor: AppColors.hazeBlue,
                        bgColor: AppColors.hazeSoft,
                        onTap: () => context.push('/ai-assistant'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 下次产检卡片
              SectionHeader(
                title: '下次产检',
                actionLabel: '全部日程',
                onAction: () => context.go('/checkups'),
              ),
              const SizedBox(height: 8),
              if (nextCheckup != null)
                BumpCard(
                  padding: const EdgeInsets.all(15),
                  onTap: () => context.push('/checkups/${nextCheckup.id}'),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${nextCheckup.weekNumber}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryCoral,
                                height: 1.0,
                              ),
                            ),
                            const Text(
                              '孕周',
                              style: TextStyle(
                                fontSize: 9.5,
                                color: AppColors.primaryCoral,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    nextCheckup.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                ),
                                if (daysUntilCheckup != null)
                                  StatusPill(
                                    text: daysUntilCheckup <= 0
                                        ? '近期'
                                        : '$daysUntilCheckup 天后',
                                    textColor: AppColors.wheatGold,
                                    bgColor: AppColors.wheatSoft,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              nextCheckup.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right_rounded,
                          size: 18, color: AppColors.textMuted),
                    ],
                  ),
                )
              else
                const BumpCard(
                  child: Text('所有产检里程碑都已完成'),
                ),
              const SizedBox(height: 18),

              // 准爸爸专属贴士 或 准妈妈今日打卡
              if (isDad) ...[
                const SectionHeader(title: '给准爸爸的本周贴士'),
                const SizedBox(height: 8),
                BumpCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.hazeSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.lightbulb_outline_rounded,
                          size: 18,
                          color: AppColors.hazeBlue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          milestone.dadTip,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.55,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '今日小满打卡',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '$completedHabits / $totalHabits',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.sageGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                BumpCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: totalHabits == 0 ? 0 : completedHabits / totalHabits,
                          minHeight: 4,
                          backgroundColor: AppColors.sageSoft,
                          valueColor: const AlwaysStoppedAnimation(AppColors.sageGreen),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: appState.todayHabits.entries.map((entry) {
                          final done = entry.value;
                          return GestureDetector(
                            onTap: () =>
                                ref.read(bumpAppProvider.notifier).toggleHabit(entry.key),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 11, vertical: 7),
                              decoration: BoxDecoration(
                                color: done ? AppColors.sageSoft : AppColors.bgCream,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: done ? AppColors.sageGreen : AppColors.borderWarm,
                                  width: 0.8,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    done
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    size: 14,
                                    color: done
                                        ? AppColors.sageGreen
                                        : AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    entry.key,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight:
                                          done ? FontWeight.w600 : FontWeight.w500,
                                      color: done
                                          ? AppColors.sageGreen
                                          : AppColors.textPrimary,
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
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _VectorToolTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? badge;
  final Color iconColor;
  final Color bgColor;
  final VoidCallback onTap;

  const _VectorToolTile({
    required this.icon,
    required this.label,
    this.badge,
    required this.iconColor,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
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
                    color: isDark ? AppColors.darkBorder : bgColor,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                if (badge != null)
                  Positioned(
                    right: -6,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppColors.primaryCoral,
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
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
