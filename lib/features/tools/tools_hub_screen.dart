import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bump_card.dart';

class ToolsHubScreen extends ConsumerWidget {
  const ToolsHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(bumpAppProvider);
    final latestKick = appState.kickSessions.isNotEmpty ? appState.kickSessions.first : null;
    final latestWeight = appState.healthMetrics
        .where((m) => m.metricType == 'weight')
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('孕期记录与工具')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.08,
              children: [
                _ToolGridCard(
                  emoji: '👣',
                  title: '数胎动',
                  subtitle: '1小时计时 · 自动合并',
                  accentBg: AppColors.primarySoft,
                  onTap: () => context.push('/tools/kicks'),
                ),
                _ToolGridCard(
                  emoji: '⏱️',
                  title: '宫缩计时',
                  subtitle: '5-1-1 临产规律提醒',
                  accentBg: AppColors.alertSoft,
                  onTap: () => context.push('/tools/contractions'),
                ),
                _ToolGridCard(
                  emoji: '📈',
                  title: '体征曲线',
                  subtitle: '体重 / 血糖 / 血压',
                  accentBg: AppColors.sageSoft,
                  onTap: () => context.push('/tools/metrics'),
                ),
                _ToolGridCard(
                  emoji: '✨',
                  title: 'AI 孕期助手',
                  subtitle: '饮食禁忌 / 症状科普',
                  accentBg: AppColors.hazeSoft,
                  onTap: () => context.push('/ai-assistant'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const SectionHeader(title: '近期记录摘要'),
            const SizedBox(height: 8),
            BumpCard(
              child: Column(
                children: [
                  _SummaryRow(
                    icon: '👣',
                    label: '最近一次胎动',
                    value: latestKick == null
                        ? '暂无记录'
                        : '${latestKick.effectiveCount} 次有效 (${DateFormat('MM/dd HH:mm').format(latestKick.startTime)})',
                  ),
                  const Divider(height: 22),
                  _SummaryRow(
                    icon: '⚖️',
                    label: '最近一次体重',
                    value: latestWeight.isEmpty
                        ? '暂无记录'
                        : '${latestWeight.first.valuePrimary.toStringAsFixed(1)} kg (${DateFormat('MM/dd').format(latestWeight.first.recordedAt)})',
                  ),
                  const Divider(height: 22),
                  _SummaryRow(
                    icon: '⏱️',
                    label: '已记录宫缩次数',
                    value: '${appState.contractionLogs.length} 次',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolGridCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color accentBg;
  final VoidCallback onTap;

  const _ToolGridCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.accentBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BumpCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkBorder : accentBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 24)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String icon;
  final String label;
  final String value;

  const _SummaryRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        const Spacer(),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
