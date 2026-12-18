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
      appBar: AppBar(title: const Text('记录与工具')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.15,
              children: [
                _ToolGridCard(
                  icon: Icons.touch_app_outlined,
                  iconColor: AppColors.primaryCoral,
                  accentBg: AppColors.primarySoft,
                  title: '数胎动',
                  subtitle: '1小时计时 · 自动合并',
                  onTap: () => context.push('/tools/kicks'),
                ),
                _ToolGridCard(
                  icon: Icons.timer_outlined,
                  iconColor: AppColors.wheatGold,
                  accentBg: AppColors.wheatSoft,
                  title: '宫缩计时',
                  subtitle: '5-1-1 临产规律提醒',
                  onTap: () => context.push('/tools/contractions'),
                ),
                _ToolGridCard(
                  icon: Icons.show_chart_rounded,
                  iconColor: AppColors.sageGreen,
                  accentBg: AppColors.sageSoft,
                  title: '体征曲线',
                  subtitle: '体重 · 血糖 · 血压',
                  onTap: () => context.push('/tools/metrics'),
                ),
                _ToolGridCard(
                  icon: Icons.auto_awesome_outlined,
                  iconColor: AppColors.hazeBlue,
                  accentBg: AppColors.hazeSoft,
                  title: 'AI 孕期助手',
                  subtitle: '饮食禁忌 · 症状科普',
                  onTap: () => context.push('/ai-assistant'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const SectionHeader(title: '近期记录'),
            const SizedBox(height: 8),
            BumpCard(
              child: Column(
                children: [
                  _SummaryRow(
                    icon: Icons.touch_app_outlined,
                    iconColor: AppColors.primaryCoral,
                    label: '最近一次胎动',
                    value: latestKick == null
                        ? '暂无记录'
                        : '${latestKick.effectiveCount} 次 (${DateFormat('MM.dd HH:mm').format(latestKick.startTime)})',
                  ),
                  const Divider(height: 22),
                  _SummaryRow(
                    icon: Icons.monitor_weight_outlined,
                    iconColor: AppColors.sageGreen,
                    label: '最近一次体重',
                    value: latestWeight.isEmpty
                        ? '暂无记录'
                        : '${latestWeight.first.valuePrimary.toStringAsFixed(1)} kg (${DateFormat('MM.dd').format(latestWeight.first.recordedAt)})',
                  ),
                  const Divider(height: 22),
                  _SummaryRow(
                    icon: Icons.timer_outlined,
                    iconColor: AppColors.wheatGold,
                    label: '已记录宫缩',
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
  final IconData icon;
  final Color iconColor;
  final Color accentBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ToolGridCard({
    required this.icon,
    required this.iconColor,
    required this.accentBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BumpCard(
      onTap: onTap,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkBorder : accentBg,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _SummaryRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: iconColor),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        const Spacer(),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
