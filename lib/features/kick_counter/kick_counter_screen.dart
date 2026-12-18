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

class KickCounterScreen extends ConsumerStatefulWidget {
  const KickCounterScreen({super.key});

  @override
  ConsumerState<KickCounterScreen> createState() => _KickCounterScreenState();
}

class _KickCounterScreenState extends ConsumerState<KickCounterScreen> {
  static const int _sessionDurationSec = 3600;
  static const int _mergeWindowSec = 300;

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
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('数胎动'),
        actions: [
          if (_startTime != null)
            TextButton(onPressed: _reset, child: const Text('重置')),
        ],
      ),
      body: AmbientMeshBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: Column(
              children: [
                GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                  radius: 26,
                  child: Column(
                    children: [
                      Text(
                        _startTime == null
                            ? '轻触中央光球开始 1 小时计时'
                            : '剩余时间  ${_formatCountdown(_remainingSec)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 22),
                      GestureDetector(
                        onTap: _recordTap,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 158,
                          height: 158,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.heroGradient,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryCoral.withAlpha(85),
                                blurRadius: 28,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(CupertinoIcons.hand_draw, color: Colors.white, size: 24),
                              const SizedBox(height: 4),
                              Text(
                                '$_effectiveCount',
                                style: const TextStyle(
                                  fontSize: 44,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.white,
                                  height: 1.05,
                                ),
                              ),
                              Text(
                                '有效次数 · 点一下',
                                style: TextStyle(
                                  color: Colors.white.withAlpha(230),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '总点击 ${_taps.length} 次 · 5 分钟内连续胎动自动合并计 1 次',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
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
                            const SizedBox(width: 10),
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
                  const GlassCard(
                    child: Text(
                      '还没有胎动记录。建议孕 28 周后每天早、中、晚各数 1 小时，每小时有效胎动 3~5 次以上通常为正常。',
                      style: TextStyle(
                          fontSize: 12.5, color: AppColors.textSecondary, height: 1.55),
                    ),
                  )
                else
                  GlassCard(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                    child: Column(
                      children: [
                        for (int i = 0; i < sessions.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: sessions[i].effectiveCount >= 3
                                        ? AppColors.sageSoft
                                        : AppColors.alertSoft,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${sessions[i].effectiveCount}次',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: sessions[i].effectiveCount >= 3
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
                                        DateFormat('MM.dd HH:mm').format(sessions[i].startTime),
                                        style: const TextStyle(
                                            fontSize: 13.5, fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '总点击 ${sessions[i].totalTaps} 次 · 用时 ${sessions[i].endTime.difference(sessions[i].startTime).inMinutes} 分钟',
                                        style: const TextStyle(
                                            fontSize: 11.5, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(CupertinoIcons.trash, size: 17),
                                  color: AppColors.textMuted,
                                  onPressed: () => ref
                                      .read(bumpAppProvider.notifier)
                                      .deleteKickSession(sessions[i].id),
                                ),
                              ],
                            ),
                          ),
                        ],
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
