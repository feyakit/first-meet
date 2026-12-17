import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/models/models.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bump_card.dart';

class ContractionTimerScreen extends ConsumerStatefulWidget {
  const ContractionTimerScreen({super.key});

  @override
  ConsumerState<ContractionTimerScreen> createState() => _ContractionTimerScreenState();
}

class _ContractionTimerScreenState extends ConsumerState<ContractionTimerScreen> {
  Timer? _timer;
  DateTime? _currentStart;
  int _elapsedSec = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleContraction() async {
    HapticFeedback.mediumImpact();
    if (_currentStart == null) {
      setState(() {
        _currentStart = DateTime.now();
        _elapsedSec = 0;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _elapsedSec++);
      });
    } else {
      _timer?.cancel();
      final end = DateTime.now();
      final start = _currentStart!;
      final duration = end.difference(start).inSeconds.clamp(1, 3600);

      final existing = ref.read(bumpAppProvider).contractionLogs;
      int? intervalSec;
      if (existing.isNotEmpty) {
        final diff = start.difference(existing.first.startTime).inSeconds;
        if (diff > 0 && diff < 7200) {
          intervalSec = diff;
        }
      }

      final log = ContractionLog(
        id: const Uuid().v4(),
        startTime: start,
        endTime: end,
        durationSec: duration,
        intervalSec: intervalSec,
      );
      setState(() {
        _currentStart = null;
        _elapsedSec = 0;
      });
      await ref.read(bumpAppProvider.notifier).addContractionLog(log);
    }
  }

  String _fmtSec(int? sec) {
    if (sec == null) return '--';
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  bool _isRegularLaborPattern(List<ContractionLog> logs) {
    final recent = logs
        .where((l) => DateTime.now().difference(l.startTime).inMinutes <= 60)
        .toList();
    if (recent.length < 4) return false;
    final avgDuration =
        recent.map((e) => e.durationSec).reduce((a, b) => a + b) / recent.length;
    final intervals = recent.where((e) => e.intervalSec != null).map((e) => e.intervalSec!).toList();
    if (intervals.isEmpty) return false;
    final avgInterval = intervals.reduce((a, b) => a + b) / intervals.length;
    return avgDuration >= 45 && avgInterval <= 360;
  }

  @override
  Widget build(BuildContext context) {
    final logs = ref.watch(bumpAppProvider).contractionLogs;
    final active = _currentStart != null;
    final isRegular = _isRegularLaborPattern(logs);

    return Scaffold(
      appBar: AppBar(
        title: const Text('宫缩计时器'),
        actions: [
          if (logs.isNotEmpty)
            TextButton(
              onPressed: () => ref.read(bumpAppProvider.notifier).clearContractionLogs(),
              child: const Text('清空'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        child: Column(
          children: [
            BumpCard(
              backgroundColor: active ? AppColors.alertSoft : null,
              child: Column(
                children: [
                  Text(
                    active ? '宫缩进行中...' : '准备记录宫缩',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: active ? AppColors.alertRed : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _fmtSec(_elapsedSec),
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w800,
                      color: active ? AppColors.alertRed : AppColors.primaryCoral,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: active ? AppColors.alertRed : AppColors.primaryCoral,
                      ),
                      onPressed: _toggleContraction,
                      child: Text(active ? '■ 宫缩结束（点击停止）' : '▶ 开始宫缩计时'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            BumpCard(
              backgroundColor: isRegular ? AppColors.alertSoft : AppColors.primarySoft,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(isRegular ? '🚨' : '💡', style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isRegular
                          ? '检测到近 1 小时宫缩较为规律，请准备好待产包，及时联系医院产科或前往急诊评估！'
                          : '临产 5-1-1 参考规律：每 5 分钟左右宫缩一次、每次持续约 1 分钟、规律持续 1 小时以上时，建议联系医院。若伴有破水、明显出血请立即就医。',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: isRegular ? AppColors.alertRed : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const SectionHeader(title: '宫缩明细表'),
            const SizedBox(height: 8),
            if (logs.isEmpty)
              const BumpCard(
                child: Text('暂无宫缩记录', style: TextStyle(color: AppColors.textSecondary)),
              )
            else
              BumpCard(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(child: Text('开始时间', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
                          Expanded(child: Text('持续时间', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
                          Expanded(child: Text('间隔时间', textAlign: TextAlign.end, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
                        ],
                      ),
                    ),
                    const Divider(),
                    ...logs.map(
                      (l) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Expanded(child: Text(DateFormat('HH:mm:ss').format(l.startTime))),
                            Expanded(
                              child: Text(
                                _fmtSec(l.durationSec),
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                _fmtSec(l.intervalSec),
                                textAlign: TextAlign.end,
                                style: const TextStyle(color: AppColors.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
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
