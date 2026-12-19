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
import '../../core/widgets/motion_widgets.dart';

/// Tab 2: 健康记录中心（常驻 3 项健康总览 + 平滑过渡分段 + IOM 医学参考曲线）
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
    final sugarsAndBp =
        appState.healthMetrics.where((m) => m.metricType != 'weight').toList();
    final kicks = appState.kickSessions;
    final totalEffectiveKicks =
        kicks.fold<int>(0, (sum, s) => sum + s.effectiveCount);
    final contractions = appState.contractionLogs;
    final doneCheckups = appState.checkups.where((c) => c.isCompleted).length;

    final width = MediaQuery.sizeOf(context).width;
    final gutter = width < 360
        ? 12.0
        : width > 716
            ? (width - 680) / 2
            : 18.0;

    final (minGain, maxGain) = config.recommendedTotalWeightGain;
    final latestWeight =
        weights.isNotEmpty ? weights.first.valuePrimary : config.preWeightKg;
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

                // 艺术感渐变光晕健康总览 Hero 卡（与首页同源设计语言）
                FadeSlideIn(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF42B893),
                            Color(0xFF49A8B8),
                            Color(0xFF6A8FF5),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.sageGreen.withAlpha(55),
                            blurRadius: 22,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -34,
                            top: -34,
                            child: Container(
                              width: 136,
                              height: 136,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withAlpha(30),
                                  width: 20,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: -26,
                            bottom: -42,
                            child: Container(
                              width: 112,
                              height: 112,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withAlpha(18),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          const Flexible(
                                            child: Text(
                                              '健康数据总览',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withAlpha(46),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              '孕 ${config.currentWeek} 周',
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SpringTap(
                                      onTap: () => context.push('/tools/metrics'),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withAlpha(52),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(CupertinoIcons.add,
                                                size: 13, color: Colors.white),
                                            SizedBox(width: 3),
                                            Text(
                                              '记体征',
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: Colors.white,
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
                                Row(
                                  children: [
                                    Expanded(
                                      child: _HeroKpiPill(
                                        label: '当前体重',
                                        value: latestWeight != null
                                            ? '${latestWeight.toStringAsFixed(1)}kg'
                                            : '--',
                                        selected: _section == 0,
                                        onTap: () =>
                                            setState(() => _section = 0),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _HeroKpiPill(
                                        label: '有效胎动',
                                        value: '$totalEffectiveKicks 次',
                                        selected: _section == 1,
                                        onTap: () =>
                                            setState(() => _section = 1),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _HeroKpiPill(
                                        label: '产检完成',
                                        value:
                                            '$doneCheckups/${appState.checkups.length}',
                                        selected: false,
                                        onTap: () => context.go('/checkups'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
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

                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  switchInCurve: Curves.easeOutCubic,
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.04),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(_section),
                    child: _buildSection(
                      context,
                      config: config,
                      weights: weights,
                      sugarsAndBp: sugarsAndBp,
                      kicks: kicks,
                      contractions: contractions,
                      latestWeight: latestWeight,
                      gain: gain,
                      minGain: minGain,
                      maxGain: maxGain,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required PregnancyConfig config,
    required List<HealthMetric> weights,
    required List<HealthMetric> sugarsAndBp,
    required List<KickSession> kicks,
    required List<ContractionLog> contractions,
    required double? latestWeight,
    required double? gain,
    required double minGain,
    required double maxGain,
  }) {
    if (_section == 0) {
      final baseWeight = config.preWeightKg ?? 52.0;
      return Column(
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('体重增长曲线',
                              style: TextStyle(
                                  fontSize: 14.5, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              Text(
                                latestWeight != null
                                    ? '${latestWeight.toStringAsFixed(1)} kg'
                                    : '-- kg',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              if (gain != null)
                                StatusPill(
                                  text:
                                      '${gain >= 0 ? '+' : ''}${gain.toStringAsFixed(1)}kg',
                                  textColor: AppColors.sageGreen,
                                  bgColor: AppColors.sageSoft,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onPressed: () => context.push('/tools/metrics'),
                      icon: const Icon(CupertinoIcons.add, size: 15),
                      label: const Text('记体重', style: TextStyle(fontSize: 12.5)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '按孕前 BMI 参考，全孕期建议总增重 ${minGain.toStringAsFixed(1)} ~ ${maxGain.toStringAsFixed(1)} kg',
                  style: const TextStyle(
                      fontSize: 11.5, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 175,
                  child: weights.length >= 2
                      ? _MiniWeightChart(metrics: weights.reversed.toList())
                      : _ReferenceGainChart(
                          baseWeight: baseWeight,
                          minGain: minGain,
                          maxGain: maxGain,
                          currentWeek: config.currentWeek.clamp(4, 40),
                        ),
                ),
                if (weights.length < 2)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      '上图为 IOM 医学标准增重参考曲线，记录 2 次体重后将叠加你的实际曲线。',
                      style: TextStyle(
                          fontSize: 11, color: AppColors.textSecondary),
                    ),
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
      );
    }

    if (_section == 1) {
      return GlassCard(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('胎动计数档案',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text('已记录 ${kicks.length} 次 · 5 分钟连续胎动自动合并',
                          style: const TextStyle(
                              fontSize: 11.5, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onPressed: () => context.push('/tools/kicks'),
                  icon: const Icon(CupertinoIcons.hand_draw, size: 15),
                  label: const Text('数胎动', style: TextStyle(fontSize: 12.5)),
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
                      Text(DateFormat('MM.dd HH:mm').format(kicks[i].startTime),
                          style: const TextStyle(fontSize: 13)),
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
      );
    }

    if (_section == 2) {
      return GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('血糖与血压监测',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700)),
                      SizedBox(height: 2),
                      Text('空腹 < 5.1 · 餐后2h < 6.7 · 血压 < 140/90',
                          style: TextStyle(
                              fontSize: 11.5, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onPressed: () => context.push('/tools/metrics'),
                  icon: const Icon(CupertinoIcons.add, size: 15),
                  label: const Text('记一笔', style: TextStyle(fontSize: 12.5)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (sugarsAndBp.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  '暂无血糖或血压记录，点击右上角即可录入并自动对比妊娠期医学参考阈值。',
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
      );
    }

    return GlassCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('宫缩计时记录',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('已记录 ${contractions.length} 次 · 支持 5-1-1 临产提醒',
                        style: const TextStyle(
                            fontSize: 11.5, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: () => context.push('/tools/contractions'),
                icon: const Icon(CupertinoIcons.timer, size: 15),
                label: const Text('去计时', style: TextStyle(fontSize: 12.5)),
              ),
            ],
          ),
          if (contractions.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 16, bottom: 8),
              child: Text(
                '孕晚期出现假性宫缩或规律阵痛时，点击「去计时」自动记录每次持续时间与间隔。',
                style: TextStyle(
                    fontSize: 12, color: AppColors.textSecondary, height: 1.5),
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
                      DateFormat('HH:mm:ss').format(contractions[i].startTime),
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
    );
  }
}

class _HeroKpiPill extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  const _HeroKpiPill({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SpringTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(selected ? 68 : 34),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withAlpha(selected ? 160 : 55),
          ),
        ),
        child: Column(
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                color: Colors.white.withAlpha(225),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// IOM 医学标准增重参考曲线（让空数据状态下也有极高专业可视化美感）
class _ReferenceGainChart extends StatelessWidget {
  final double baseWeight;
  final double minGain;
  final double maxGain;
  final int currentWeek;

  const _ReferenceGainChart({
    required this.baseWeight,
    required this.minGain,
    required this.maxGain,
    required this.currentWeek,
  });

  @override
  Widget build(BuildContext context) {
    final midGain = (minGain + maxGain) / 2;
    const weeks = [4.0, 12.0, 20.0, 28.0, 36.0, 40.0];
    const ratios = [0.02, 0.12, 0.36, 0.64, 0.90, 1.0];
    final spots = [
      for (int i = 0; i < weeks.length; i++)
        FlSpot(weeks[i], baseWeight + midGain * ratios[i]),
    ];

    return LineChart(
      LineChartData(
        minX: 4,
        maxX: 40,
        minY: (baseWeight - 1).floorToDouble(),
        maxY: (baseWeight + maxGain + 1).ceilToDouble(),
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
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 8,
              getTitlesWidget: (v, _) => Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '${v.toInt()}周',
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.textSecondary),
                ),
              ),
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            gradient: AppColors.heroGradient,
            barWidth: 2.8,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primaryCoral.withAlpha(26),
            ),
          ),
        ],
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
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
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
