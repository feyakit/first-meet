import 'package:flutter/cupertino.dart';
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
    final latestKick =
        appState.kickSessions.isNotEmpty ? appState.kickSessions.first : null;
    final latestWeight =
        appState.healthMetrics.where((m) => m.metricType == 'weight').toList();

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
            padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '记录与工具',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                const Text(
                  '记录身体变化，查看近期数据',
                  style:
                      TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),
                GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: width >= 560 ? 3 : 2,
                    mainAxisSpacing: 11,
                    crossAxisSpacing: 11,
                    mainAxisExtent: 144,
                  ),
                  children: [
                    _GlassToolCard(
                      icon: CupertinoIcons.hand_draw,
                      gradient: const [Color(0xFFFF8BA7), Color(0xFFEA6B8B)],
                      title: '数胎动',
                      subtitle: '1小时计时 · 自动合并',
                      onTap: () => context.push('/tools/kicks'),
                    ),
                    _GlassToolCard(
                      icon: CupertinoIcons.timer,
                      gradient: const [Color(0xFFF6C270), Color(0xFFE09F46)],
                      title: '宫缩计时',
                      subtitle: '5-1-1 临产规律提醒',
                      onTap: () => context.push('/tools/contractions'),
                    ),
                    _GlassToolCard(
                      icon: CupertinoIcons.waveform_path_ecg,
                      gradient: const [Color(0xFF6AD0A8), Color(0xFF42A883)],
                      title: '体征曲线',
                      subtitle: '体重 · 血糖 · 血压',
                      onTap: () => context.push('/tools/metrics'),
                    ),
                    _GlassToolCard(
                      icon: CupertinoIcons.search,
                      gradient: const [Color(0xFFFFA57A), Color(0xFFE87A5D)],
                      title: '能不能吃',
                      subtitle: '离线食物红绿灯速查',
                      onTap: () => context.push('/food-guide'),
                    ),
                    _GlassToolCard(
                      icon: CupertinoIcons.sparkles,
                      gradient: const [Color(0xFF8EA8FF), Color(0xFF5D8BF4)],
                      title: 'AI 孕期助手',
                      subtitle: '结合孕周随时问答',
                      onTap: () => context.push('/ai-assistant'),
                    ),
                    _GlassToolCard(
                      icon: CupertinoIcons.phone_fill,
                      gradient: const [Color(0xFFF28B9C), Color(0xFFD95B73)],
                      title: '住院紧急卡',
                      subtitle: '产科电话 · 血型过敏史',
                      onTap: () => context.push('/emergency-card'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const SectionHeader(title: '近期健康摘要'),
                const SizedBox(height: 8),
                GlassCard(
                  padding: const EdgeInsets.all(15),
                  radius: 22,
                  child: Column(
                    children: [
                      _SummaryRow(
                        icon: CupertinoIcons.hand_draw,
                        iconColor: AppColors.primaryCoral,
                        label: '最近一次胎动',
                        value: latestKick == null
                            ? '暂无记录'
                            : '${latestKick.effectiveCount} 次 · ${DateFormat('MM.dd HH:mm').format(latestKick.startTime)}',
                      ),
                      const Divider(height: 20),
                      _SummaryRow(
                        icon: CupertinoIcons.waveform_path_ecg,
                        iconColor: AppColors.sageGreen,
                        label: '最近一次体重',
                        value: latestWeight.isEmpty
                            ? '暂无记录'
                            : '${latestWeight.first.valuePrimary.toStringAsFixed(1)} kg · ${DateFormat('MM.dd').format(latestWeight.first.recordedAt)}',
                      ),
                      const Divider(height: 20),
                      _SummaryRow(
                        icon: CupertinoIcons.timer,
                        iconColor: AppColors.wheatGold,
                        label: '已记录宫缩',
                        value: '${appState.contractionLogs.length} 次',
                      ),
                      const Divider(height: 20),
                      _SummaryRow(
                        icon: CupertinoIcons.smiley,
                        iconColor: AppColors.hazeBlue,
                        label: '今日状态标签',
                        value: appState.todayMoods.isEmpty
                            ? '未记录'
                            : appState.todayMoods.take(2).join(' · '),
                      ),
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

class _GlassToolCard extends StatelessWidget {
  final IconData icon;
  final List<Color> gradient;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _GlassToolCard({
    required this.icon,
    required this.gradient,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(13),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 36,
            height: 36,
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
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, size: 17, color: Colors.white),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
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
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 10),
        Text(label,
            style: const TextStyle(
                fontSize: 12.5, color: AppColors.textSecondary)),
        const SizedBox(width: 10),
        Expanded(
            child: Text(value,
                textAlign: TextAlign.end,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600))),
      ],
    );
  }
}
