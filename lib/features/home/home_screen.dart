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
    final CheckupItem? nextCheckup = upcomingCheckups.isNotEmpty ? upcomingCheckups.first : null;

    final todayKicks = appState.kickSessions.where((s) {
      final now = DateTime.now();
      return s.startTime.year == now.year &&
          s.startTime.month == now.month &&
          s.startTime.day == now.day;
    }).length;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 顶部问候与角色标签
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_greeting()}，${config.nickname}',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${config.babyNickname} 正在健康成长',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                  StatusPill(
                    text: isDad ? '准爸爸视角 · ${config.inviteCode}' : '家庭码 ${config.inviteCode}',
                    textColor: isDad ? AppColors.hazeBlue : AppColors.sageGreen,
                    bgColor: isDad ? AppColors.hazeSoft : AppColors.sageSoft,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 孕周核心卡片
              BumpCard(
                backgroundColor: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkCard
                    : AppColors.primarySoft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '孕 ${config.currentWeek} 周 + ${config.currentDayRemainder} 天',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryCoral,
                          ),
                        ),
                        StatusPill(
                          text: '距预产期 ${config.daysRemaining} 天',
                          textColor: AppColors.primaryCoral,
                          bgColor: Colors.white.withAlpha(220),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: config.progress,
                        minHeight: 8,
                        backgroundColor: Colors.white.withAlpha(180),
                        valueColor: const AlwaysStoppedAnimation(AppColors.primaryCoral),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '已完成 ${(config.progress * 100).toStringAsFixed(0)}% · 预产期 ${DateFormat('yyyy-MM-dd').format(config.dueDate)}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(220),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(milestone.emoji, style: const TextStyle(fontSize: 32)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '像${milestone.sizeName}一样大',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${milestone.lengthText} · ${milestone.weightText}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryCoral,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                milestone.babyNote,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 快捷操作栏
              Row(
                children: [
                  Expanded(
                    child: _QuickActionChip(
                      emoji: '👣',
                      label: '数胎动',
                      subtitle: '今日 $todayKicks 次',
                      onTap: () => context.push('/tools/kicks'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionChip(
                      emoji: '⚖️',
                      label: '记体征',
                      subtitle: '体重/血糖',
                      onTap: () => context.push('/tools/metrics'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionChip(
                      emoji: '✨',
                      label: '问 AI',
                      subtitle: '孕周助手',
                      onTap: () => context.push('/ai-assistant'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 下次产检卡片
              SectionHeader(
                title: '📅 下次产检',
                actionLabel: '全部日程',
                onAction: () => context.go('/checkups'),
              ),
              const SizedBox(height: 6),
              if (nextCheckup != null)
                BumpCard(
                  onTap: () => context.push('/checkups/${nextCheckup.id}'),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.hazeSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          '${nextCheckup.weekNumber}周',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.hazeBlue,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nextCheckup.title,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              nextCheckup.scheduledDate != null
                                  ? '预计 ${DateFormat('MM月dd日').format(nextCheckup.scheduledDate!)} · ${nextCheckup.description}'
                                  : nextCheckup.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                    ],
                  ),
                )
              else
                const BumpCard(
                  child: Text('所有产检里程碑都已完成啦 🎉'),
                ),
              const SizedBox(height: 18),

              // 准爸爸专属贴士 或 准妈妈今日轻打卡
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
                          style: const TextStyle(fontSize: 14, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                const SectionHeader(title: '✅ 今日轻打卡'),
                const SizedBox(height: 6),
                BumpCard(
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: appState.todayHabits.entries.map((entry) {
                      final done = entry.value;
                      return FilterChip(
                        selected: done,
                        label: Text(entry.key),
                        selectedColor: AppColors.sageSoft,
                        checkmarkColor: AppColors.sageGreen,
                        onSelected: (_) =>
                            ref.read(bumpAppProvider.notifier).toggleHabit(entry.key),
                      );
                    }).toList(),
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

class _QuickActionChip extends StatelessWidget {
  final String emoji;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionChip({
    required this.emoji,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BumpCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      onTap: onTap,
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
