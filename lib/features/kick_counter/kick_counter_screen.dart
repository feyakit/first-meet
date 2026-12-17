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

class KickCounterScreen extends ConsumerStatefulWidget {
  const KickCounterScreen({super.key});

  @override
  ConsumerState<KickCounterScreen> createState() => _KickCounterScreenState();
}

class _KickCounterScreenState extends ConsumerState<KickCounterScreen> {
  static const int _sessionDurationSec = 3600; // 1 小时
  static const int _mergeWindowSec = 300; // 5 分钟内连续胎动合并计 1 次

  Timer? _timer;
  DateTime? _startTime;
  int _remainingSec = _sessionDurationSec;
  bool _isRunning = false;
  final List<DateTime> _taps = [];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int get _effectiveCount {
    if (_taps.isEmpty) return 0;
    int count = 0;
    DateTime? lastEffective;
    for (final tap in _taps) {
      if (lastEffective == null || tap.difference(lastEffective).inSeconds >= _mergeWindowSec) {
        count++;
        lastEffective = tap;
      }
    }
    return count;
  }

  void _recordTap() {
    HapticFeedback.mediumImpact();
    final now = DateTime.now();
    setState(() {
      if (_startTime == null) {
        _startTime = now;
        _isRunning = true;
        _startTimer();
      } else if (!_isRunning) {
        _isRunning = true;
        _startTimer();
      }
      _taps.add(now);
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingSec <= 1) {
        t.cancel();
        _finishAndSave();
      } else {
        setState(() => _remainingSec--);
      }
    });
  }

  void _togglePause() {
    if (_startTime == null) return;
    setState(() {
      _isRunning = !_isRunning;
      if (_isRunning) {
        _startTimer();
      } else {
        _timer?.cancel();
      }
    });
  }

  Future<void> _finishAndSave() async {
    _timer?.cancel();
    if (_startTime == null || _taps.isEmpty) {
      _reset();
      return;
    }

    final session = KickSession(
      id: const Uuid().v4(),
      startTime: _startTime!,
      endTime: DateTime.now(),
      effectiveCount: _effectiveCount,
      totalTaps: _taps.length,
      tapTimestamps: List.from(_taps),
    );
    await ref.read(bumpAppProvider.notifier).addKickSession(session);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已保存：本次有效胎动 ${session.effectiveCount} 次')),
      );
    }
    _reset();
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _startTime = null;
      _remainingSec = _sessionDurationSec;
      _isRunning = false;
      _taps.clear();
    });
  }

  String _formatCountdown(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final sessions = ref.watch(bumpAppProvider).kickSessions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('数胎动'),
        actions: [
          if (_startTime != null)
            TextButton(
              onPressed: _reset,
              child: const Text('重置'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        child: Column(
          children: [
            BumpCard(
              child: Column(
                children: [
                  Text(
                    _startTime == null ? '点击下方大按钮开始 1 小时计时' : '剩余时间 ${_formatCountdown(_remainingSec)}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 22),
                  GestureDetector(
                    onTap: _recordTap,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF0A28A), AppColors.primaryCoral],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryCoral.withAlpha(80),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('👣', style: TextStyle(fontSize: 34)),
                          const SizedBox(height: 4),
                          Text(
                            '$_effectiveCount',
                            style: const TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.1,
                            ),
                          ),
                          const Text(
                            '有效次数 · 点一下',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '总点击 ${_taps.length} 次（5 分钟内连续胎动自动合并计 1 次）',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  if (_startTime != null) ...[
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _togglePause,
                            child: Text(_isRunning ? '暂停' : '继续'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: _finishAndSave,
                            child: const Text('结束并保存'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            const SectionHeader(title: '历史胎动记录'),
            const SizedBox(height: 8),
            if (sessions.isEmpty)
              const BumpCard(
                child: Text(
                  '还没有胎动记录。建议孕 28 周后每天早、中、晚各数 1 小时，每小时有效胎动 3~5 次以上通常为正常。',
                  style: TextStyle(color: AppColors.textSecondary, height: 1.5),
                ),
              )
            else
              ...sessions.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: BumpCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: s.effectiveCount >= 3
                                ? AppColors.sageSoft
                                : AppColors.alertSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '${s.effectiveCount}次',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: s.effectiveCount >= 3
                                  ? AppColors.sageGreen
                                  : AppColors.alertRed,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormat('MM月dd日 HH:mm').format(s.startTime),
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '总点击 ${s.totalTaps} 次 · 用时 ${s.endTime.difference(s.startTime).inMinutes} 分钟',
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, size: 20),
                          color: AppColors.textSecondary,
                          onPressed: () =>
                              ref.read(bumpAppProvider.notifier).deleteKickSession(s.id),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
