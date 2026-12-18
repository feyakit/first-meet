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
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 顶部问候与家庭状态胶囊
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_greeting()}，${config.nickname}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '小满孕记 · ${config.babyNickname} 的成长第 ${config.gestationalDays} 天',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => context.push('/settings'),
                    child: StatusPill(
                      text: isDad ? '准爸爸' : '码 ${config.inviteCode}',
                      textColor: isDad ? AppColors.hazeBlue : AppColors.sageGreen,
                      bgColor: isDad ? AppColors.hazeSoft : AppColors.sageSoft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 升级版：柔珊瑚渐变主视觉孕周卡 + 圆形进度环
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryCoral.withAlpha(65),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(45),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '预产期 ${DateFormat('yyyy年MM月dd日').format(config.dueDate)}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    '${config.currentWeek}',
                                    style: const TextStyle(
                                      fontSize: 38,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.0,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '周 + ${config.currentDayRemainder} 天',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '距离见面还有 ${config.daysRemaining} 天',
                                style: TextStyle(
                                  color: Colors.white.withAlpha(230),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // 圆形孕周进度环 + 宝宝大小图标
                        SizedBox(
                          width: 82,
                          height: 82,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 82,
                                height: 82,
                                child: CircularProgressIndicator(
                                  value: config.progress,
                                  strokeWidth: 6,
                                  backgroundColor: Colors.white.withAlpha(55),
                                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                                  strokeCap: StrokeCap.round,
                                ),
                              ),
                              Container(
                                width: 64,
                                height: 64,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(235),
                                  shape: BoxShape.circle,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(milestone.emoji, style: const TextStyle(fontSize: 24)),
                                    Text(
                                      '${(config.progress * 100).toStringAsFixed(0)}%',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primaryCoral,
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
                    const SizedBox(height: 16),
                    // 小满物语条
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(38),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '像${milestone.sizeName}一样大 · ${milestone.lengthText} · ${milestone.weightText}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  milestone.babyNote,
                                  style: TextStyle(
                                    color: Colors.white.withAlpha(235),
                                    fontSize: 12,
                                    height: 1.4,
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
              const SizedBox(height: 16),

              // 四宫格微彩快捷工具栏
              BumpCard(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: _QuickToolTile(
                        emoji: '👣',
                        label: '数胎动',
                        badge: '$todayKicks次',
                        bgColor: AppColors.primarySoft,
                        onTap: () => context.push('/tools/kicks'),
                      ),
                    ),
                    Expanded(
                      child: _QuickToolTile(
                        emoji: '⏱️',
                        label: '记宫缩',
                        bgColor: AppColors.wheatSoft,
                        onTap: () => context.push('/tools/contractions'),
                      ),
                    ),
                    Expanded(
                      child: _QuickToolTile(
                        emoji: '⚖️',
                        label: '体征曲线',
                        bgColor: AppColors.sageSoft,
                        onTap: () => context.push('/tools/metrics'),
                      ),
                    ),
                    Expanded(
                      child: _QuickToolTile(
                        emoji: '✨',
                        label: 'AI 助手',
                        bgColor: AppColors.hazeSoft,
                        onTap: () => context.push('/ai-assistant'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 下次产检卡片（左侧状态色条 + 倒计时天数徽章）
              SectionHeader(
                title: '📅 下次产检提醒',
                actionLabel: '全部日程',
                onAction: () => context.go('/checkups'),
              ),
              const SizedBox(height: 6),
              if (nextCheckup != null)
                BumpCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => context.push('/checkups/${nextCheckup.id}'),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          decoration: BoxDecoration(
                            color: AppColors.primaryCoral,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  StatusPill(
                                    text: '孕 ${nextCheckup.weekNumber} 周',
                                    textColor: AppColors.primaryCoral,
                                    bgColor: AppColors.primarySoft,
                                  ),
                                  const SizedBox(width: 8),
                                  if (daysUntilCheckup != null)
                                    StatusPill(
                                      text: daysUntilCheckup <= 0
                                          ? '就在近期'
                                          : '还有 $daysUntilCheckup 天',
                                      textColor: AppColors.wheatGold,
                                      bgColor: AppColors.wheatSoft,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                nextCheckup.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                nextCheckup.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                )
              else
                const BumpCard(
                  child: Text('所有产检里程碑都已完成啦 🎉'),
                ),
              const SizedBox(height: 18),

              // 准爸爸专属贴士 或 准妈妈今日轻打卡（带进度条）
              if (isDad) ...[
                const SectionHeader(title: '👨‍🍼 给准爸爸的本周小贴士'),
                const SizedBox(height: 6),
                BumpCard(
                  backgroundColor: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkCard
                      : AppColors.hazeSoft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('💡', style: TextStyle(fontSize: 22)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          milestone.dadTip,
                          style: const TextStyle(fontSize: 14, height: 1.55),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '🌿 今日小满打卡',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      '$completedHabits / $totalHabits 已完成',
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
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: totalHabits == 0 ? 0 : completedHabits / totalHabits,
                          minHeight: 6,
                          backgroundColor: AppColors.sageSoft,
                          valueColor: const AlwaysStoppedAnimation(AppColors.sageGreen),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: appState.todayHabits.entries.map((entry) {
                          final done = entry.value;
                          return FilterChip(
                            selected: done,
                            label: Text(entry.key),
                            selectedColor: AppColors.sageSoft,
                            checkmarkColor: AppColors.sageGreen,
                            side: BorderSide(
                              color: done ? AppColors.sageGreen : AppColors.borderWarm,
                            ),
                            onSelected: (_) =>
                                ref.read(bumpAppProvider.notifier).toggleHabit(entry.key),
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

class _QuickToolTile extends StatelessWidget {
  final String emoji;
  final String label;
  final String? badge;
  final Color bgColor;
  final VoidCallback onTap;

  const _QuickToolTile({
    required this.emoji,
    required this.label,
    this.badge,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBorder : bgColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 22)),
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
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
