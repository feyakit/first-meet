import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/models/models.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bump_card.dart';
import '../../core/widgets/motion_widgets.dart';

class ContractionTimerScreen extends ConsumerStatefulWidget {
  const ContractionTimerScreen({super.key});

  @override
  ConsumerState<ContractionTimerScreen> createState() => _ContractionTimerScreenState();
}

class _ContractionTimerScreenState extends ConsumerState<ContractionTimerScreen>
    with WidgetsBindingObserver {
  Timer? _timer;
  DateTime? _currentStart;
  int _elapsedSec = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _currentStart != null) {
      setState(() {
        _elapsedSec = DateTime.now().difference(_currentStart!).inSeconds;
      });
    }
  }

  void _toggleContraction() async {
    HapticFeedback.mediumImpact();
    if (_currentStart == null) {
      setState(() {
        _currentStart = DateTime.now();
        _elapsedSec = 0;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_currentStart != null && mounted) {
          setState(() {
            _elapsedSec = DateTime.now().difference(_currentStart!).inSeconds;
          });
        }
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
    final intervals =
        recent.where((e) => e.intervalSec != null).map((e) => e.intervalSec!).toList();
    if (intervals.isEmpty) return false;
    final avgInterval = intervals.reduce((a, b) => a + b) / intervals.length;
    return avgDuration >= 45 && avgInterval <= 360;
  }

  @override
  Widget build(BuildContext context) {
    final logs = ref.watch(bumpAppProvider).contractionLogs;
    final active = _currentStart != null;
    final isRegular = _isRegularLaborPattern(logs);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('宫缩计时'),
        actions: [
          if (logs.isNotEmpty)
            TextButton(
              onPressed: () => ref.read(bumpAppProvider.notifier).clearContractionLogs(),
              child: const Text('清空'),
            ),
        ],
      ),
      body: AmbientMeshBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: Column(
              children: [
                FadeSlideIn(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                      decoration: BoxDecoration(
                        gradient: active
                            ? const LinearGradient(
                                colors: [Color(0xFFF05E73), Color(0xFFFF8C76)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : const LinearGradient(
                                colors: [Color(0xFFE7A94E), Color(0xFFF28B82)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                        boxShadow: [
                          BoxShadow(
                            color: (active ? AppColors.alertRed : AppColors.wheatGold)
                                .withAlpha(65),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(48),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              active ? '宫缩进行中' : '准备记录宫缩',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _fmtSec(_elapsedSec),
                            style: const TextStyle(
                              fontSize: 52,
                              fontWeight: FontWeight.w300,
                              fontFeatures: [FontFeature.tabularFigures()],
                              color: Colors.white,
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SpringTap(
                            onTap: _toggleContraction,
                            child: Container(
                              width: double.infinity,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    active
                                        ? CupertinoIcons.stop_fill
                                        : CupertinoIcons.play_fill,
                                    size: 16,
                                    color: active
                                        ? AppColors.alertRed
                                        : AppColors.wheatGold,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    active ? '宫缩结束' : '开始宫缩计时',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: active
                                          ? AppColors.alertRed
                                          : AppColors.wheatGold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                GlassCard(
                  padding: const EdgeInsets.all(14),
                  radius: 20,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        isRegular
                            ? CupertinoIcons.exclamationmark_triangle_fill
                            : CupertinoIcons.info_circle,
                        size: 18,
                        color: isRegular ? AppColors.alertRed : AppColors.wheatGold,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isRegular
                              ? '检测到近 1 小时宫缩较为规律，请准备好待产包，及时联系医院产科评估！'
                              : '临产 5-1-1 参考：每 5 分钟宫缩一次、每次持续约 1 分钟、规律持续 1 小时以上时建议联系医院。若破水或明显出血请立即就医。',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: isRegular
                                ? AppColors.alertRed
                                : (isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.textSecondary),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const SectionHeader(title: '宫缩明细'),
                const SizedBox(height: 8),
                if (logs.isEmpty)
                  const GlassCard(
                    child: Text('暂无宫缩记录',
                        style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                  )
                else
                  GlassCard(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    child: Column(
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text('开始时间',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                        color: AppColors.textSecondary)),
                              ),
                              Expanded(
                                child: Text('持续时间',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                        color: AppColors.textSecondary)),
                              ),
                              Expanded(
                                child: Text('间隔时间',
                                    textAlign: TextAlign.end,
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                        color: AppColors.textSecondary)),
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        ...logs.map(
                          (l) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    DateFormat('HH:mm:ss').format(l.startTime),
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    _fmtSec(l.durationSec),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontSize: 13, fontWeight: FontWeight.w600),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    _fmtSec(l.intervalSec),
                                    textAlign: TextAlign.end,
                                    style: const TextStyle(
                                        fontSize: 13, color: AppColors.textSecondary),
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
        ),
      ),
    );
  }
}
