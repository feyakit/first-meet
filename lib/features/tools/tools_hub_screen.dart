import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/models/models.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bump_card.dart';

/// Tab 2: 健康记录中心（告别套娃菜单，直接查看体重/胎动/血糖血压/宫缩数据并一键记录）
class ToolsHubScreen extends ConsumerStatefulWidget {
  const ToolsHubScreen({super.key});

  @override
  ConsumerState<ToolsHubScreen> createState() => _ToolsHubScreenState();
}

class _ToolsHubScreenState extends ConsumerState<ToolsHubScreen> {
  int _section = 0; // 0: 体重, 1: 胎动, 2: 血糖血压, 3: 宫缩

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(bumpAppProvider);
    final config = appState.config;
    final weights =
        appState.healthMetrics.where((m) => m.metricType == 'weight').toList();
    final sugarsAndBp = appState.healthMetrics
        .where((m) => m.metricType != 'weight')
        .toList();
    final kicks = appState.kickSessions;
    final contractions = appState.contractionLogs;

    final width = MediaQuery.sizeOf(context).width;
    final gutter = width < 360
        ? 12.0
        : width > 716
            ? (width - 680) / 2
            : 18.0;

    final (minGain, maxGain) = config.recommendedTotalWeightGain;
    final latestWeight = weights.isNotEmpty
        ? weights.first.valuePrimary
        : config.preWeightKg;
    final gain = (latestWeight != null && config.preWeightKg != null)
        ? latestWeight - config.preWeightKg!
        : null;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AmbientMeshBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '健康记录',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                const Text(
                  '体重、胎动、血糖血压与宫缩数据中心',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),

                SoftSegmentedSwitch<int>(
                  items: const [
                    (0, '体重'),
                    (1, '胎动'),
                    (2, '血糖血压'),
                    (3, '宫缩'),
                  ],
                  selected: _section,
                  onChanged: (v) => setState(() => _section = v),
                ),
                const SizedBox(height: 14),

                if (_section == 0) ...[
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('当前体重',
                                    style: TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textSecondary)),
                                const SizedBox(height: 2),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      latestWeight != null
                                          ? latestWeight.toStringAsFixed(1)
                                          : '--',
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Text('kg',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary)),
                                    if (gain != null) ...[
                                      const SizedBox(width: 8),
                                      StatusPill(
                                        text:
                                            '${gain >= 0 ? '+' : ''}${gain.toStringAsFixed(1)}kg',
                                        textColor: AppColors.sageGreen,
                                        bgColor: AppColors.sageSoft,
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 38),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                              ),
                              onPressed: () => context.push('/tools/metrics'),
                              icon: const Icon(CupertinoIcons.add, size: 15),
                              label: const Text('记体重', style: TextStyle(fontSize: 13)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '孕期建议总增重参考：${minGain.toStringAsFixed(1)} ~ ${maxGain.toStringAsFixed(1)} kg',
                          style: const TextStyle(
                              fontSize: 11.5, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 14),
                        if (weights.length < 2)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 22),
                            child: Center(
                              child: Text(
                                '记录 2 次及以上体重后将自动绘制增长曲线',
                                style: TextStyle(
                                    fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ),
                          )
                        else
                          SizedBox(
                            height: 165,
                            child: _MiniWeightChart(metrics: weights.reversed.toList()),
                          ),
                      ],
                    ),
                  ),
                  if (weights.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      child: Column(
                        children: [
                          for (int i = 0; i < weights.take(6).length; i++) ...[
                            if (i > 0) const Divider(height: 1),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    DateFormat('yyyy.MM.dd HH:mm')
                                        .format(weights[i].recordedAt),
                                    style: const TextStyle(
                                        fontSize: 12.5, color: AppColors.textSecondary),
                                  ),
                                  Text(
                                    '${weights[i].valuePrimary.toStringAsFixed(1)} kg',
                                    style: const TextStyle(
                                        fontSize: 14, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],

                if (_section == 1) ...[
                  GlassCard(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('累计胎动记录',
                                    style: TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textSecondary)),
                                const SizedBox(height: 2),
                                Text(
                                  '${kicks.length} 次记录',
                                  style: const TextStyle(
                                      fontSize: 22, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 40),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                              ),
                              onPressed: () => context.push('/tools/kicks'),
                              icon: const Icon(CupertinoIcons.hand_draw, size: 16),
                              label: const Text('开始数胎动', style: TextStyle(fontSize: 13)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (kicks.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              '孕 28 周后建议早中晚各数 1 小时，每小时有效胎动 3~5 次以上通常为正常。',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                  height: 1.5),
                            ),
                          )
                        else ...[
                          const Divider(height: 1),
                          for (int i = 0; i < kicks.take(8).length; i++) ...[
                            if (i > 0) const Divider(height: 1),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    DateFormat('MM.dd HH:mm').format(kicks[i].startTime),
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  StatusPill(
                                    text: '有效 ${kicks[i].effectiveCount} 次',
                                    textColor: kicks[i].effectiveCount >= 3
                                        ? AppColors.sageGreen
                                        : AppColors.alertRed,
                                    bgColor: kicks[i].effectiveCount >= 3
                                        ? AppColors.sageSoft
                                        : AppColors.alertSoft,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ],

                if (_section == 2) ...[
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('血糖与血压监测',
                                    style: TextStyle(
                                        fontSize: 15, fontWeight: FontWeight.w700)),
                                SizedBox(height: 2),
                                Text('空腹血糖 < 5.1 · 餐后2h < 6.7',
                                    style: TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textSecondary)),
                              ],
                            ),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 38),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                              ),
                              onPressed: () => context.push('/tools/metrics'),
                              icon: const Icon(CupertinoIcons.add, size: 15),
                              label: const Text('记一笔', style: TextStyle(fontSize: 13)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (sugarsAndBp.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              '暂无血糖或血压记录，点击右上角即可录入并自动对比妊娠期正常阈值。',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                  height: 1.5),
                            ),
                          )
                        else ...[
                          const Divider(height: 1),
                          for (int i = 0; i < sugarsAndBp.take(8).length; i++) ...[
                            if (i > 0) const Divider(height: 1),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${sugarsAndBp[i].tag ?? '血压'} · ${DateFormat('MM.dd HH:mm').format(sugarsAndBp[i].recordedAt)}',
                                    style: const TextStyle(
                                        fontSize: 12.5, color: AppColors.textSecondary),
                                  ),
                                  Text(
                                    sugarsAndBp[i].metricType == 'blood_sugar'
                                        ? '${sugarsAndBp[i].valuePrimary.toStringAsFixed(1)} mmol/L'
                                        : '${sugarsAndBp[i].valuePrimary.toInt()}/${sugarsAndBp[i].valueSecondary?.toInt() ?? "--"}',
                                    style: const TextStyle(
                                        fontSize: 13.5, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ],

                if (_section == 3) ...[
                  GlassCard(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('宫缩计时记录',
                                    style: TextStyle(
                                        fontSize: 15, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 2),
                                Text(
                                  '已记录 ${contractions.length} 次 · 支持 5-1-1 临产提醒',
                                  style: const TextStyle(
                                      fontSize: 11.5, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 38),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                              ),
                              onPressed: () => context.push('/tools/contractions'),
                              icon: const Icon(CupertinoIcons.timer, size: 15),
                              label: const Text('去计时', style: TextStyle(fontSize: 13)),
                            ),
                          ],
                        ),
                        if (contractions.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(top: 16, bottom: 8),
                            child: Text(
                              '孕晚期出现假性宫缩或规律阵痛时，点击「去计时」自动记录每次持续时间与间隔。',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                  height: 1.5),
                            ),
                          )
                        else ...[
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          for (int i = 0; i < contractions.take(6).length; i++) ...[
                            if (i > 0) const Divider(height: 1),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    DateFormat('HH:mm:ss')
                                        .format(contractions[i].startTime),
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  Text(
                                    '持续 ${contractions[i].durationSec}秒',
                                    style: const TextStyle(
                                        fontSize: 13, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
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

class _MiniWeightChart extends StatelessWidget {
  final List<HealthMetric> metrics;
  const _MiniWeightChart({required this.metrics});

  @override
  Widget build(BuildContext context) {
    final spots = [
      for (int i = 0; i < metrics.length; i++)
        FlSpot(i.toDouble(), metrics[i].valuePrimary),
    ];
    final values = metrics.map((e) => e.valuePrimary);
    final minY = (values.reduce((a, b) => a < b ? a : b) - 1.5).floorToDouble();
    final maxY = (values.reduce((a, b) => a > b ? a : b) + 1.5).ceilToDouble();

    return LineChart(
      LineChartData(
        minY: minY,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: AppColors.borderWarm.withAlpha(140),
            strokeWidth: 0.8,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              getTitlesWidget: (v, _) {
                final idx = v.toInt();
                if (idx < 0 || idx >= metrics.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    DateFormat('MM.dd').format(metrics[idx].recordedAt),
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textSecondary),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            gradient: AppColors.heroGradient,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primaryCoral.withAlpha(28),
            ),
          ),
        ],
      ),
    );
  }
}
