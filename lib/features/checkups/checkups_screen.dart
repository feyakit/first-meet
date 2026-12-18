import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/models/models.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bump_card.dart';
import '../../core/widgets/motion_widgets.dart';

class CheckupsScreen extends ConsumerWidget {
  const CheckupsScreen({super.key});

  Future<void> _showAddCheckup(BuildContext context, WidgetRef ref) async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final weekCtrl = TextEditingController(
      text: ref.read(bumpAppProvider).config.currentWeek.toString(),
    );

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('新增产检日程', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            TextField(
              controller: weekCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: '孕周'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: '产检项目名称（如：复查 B 超）'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: '注意事项 / 说明'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  if (titleCtrl.text.trim().isEmpty) return;
                  final week = int.tryParse(weekCtrl.text.trim()) ?? 20;
                  final lmp = ref.read(bumpAppProvider).config.lmpDate;
                  final item = CheckupItem(
                    id: const Uuid().v4(),
                    weekNumber: week,
                    title: titleCtrl.text.trim(),
                    description: descCtrl.text.trim(),
                    scheduledDate: lmp.add(Duration(days: week * 7)),
                  );
                  await ref.read(bumpAppProvider.notifier).addCheckup(item);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('添加到时间轴'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(bumpAppProvider);
    final currentWeek = appState.config.currentWeek;
    final checkups = appState.checkups;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AmbientMeshBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 16, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('产检档案',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                        SizedBox(height: 2),
                        Text('标准产检指南 · B 超估重 · AI 报告解读',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                    IconButton(
                      onPressed: () => _showAddCheckup(context, ref),
                      icon: const Icon(CupertinoIcons.add_circled,
                          size: 24, color: AppColors.primaryCoral),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Builder(builder: (context) {
                  final doneCount = checkups.where((e) => e.isCompleted).length;
                  final totalCount = checkups.length;
                  final progress = totalCount == 0 ? 0.0 : doneCount / totalCount;
                  final pending = checkups.where((c) => !c.isCompleted).toList();
                  final upcoming = pending.where((c) => c.weekNumber >= currentWeek).toList();
                  final nextItem = upcoming.isNotEmpty
                      ? upcoming.first
                      : (pending.isNotEmpty ? pending.first : null);

                  return FadeSlideIn(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF6B8FF5),
                              Color(0xFF8C86F2),
                              Color(0xFFE584B5),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.hazeBlue.withAlpha(60),
                              blurRadius: 22,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -30,
                              top: -30,
                              child: Container(
                                width: 130,
                                height: 130,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withAlpha(30),
                                    width: 18,
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 9, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withAlpha(46),
                                            borderRadius: BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            nextItem != null
                                                ? '下次重点 · 孕 ${nextItem.weekNumber} 周'
                                                : '全部产检已完成',
                                            style: const TextStyle(
                                              fontSize: 10.5,
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          nextItem?.title ?? '恭喜完成所有产检计划',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          nextItem?.scheduledDate != null
                                              ? '预计日期 ${DateFormat('yyyy.MM.dd').format(nextItem!.scheduledDate!)}'
                                              : '点击下方任意产检查看检查参考与 B 超估重',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: Colors.white.withAlpha(220),
                                          ),
                                        ),
                                        if (nextItem != null) ...[
                                          const SizedBox(height: 10),
                                          SpringTap(
                                            onTap: () =>
                                                context.push('/checkups/${nextItem.id}'),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 11, vertical: 5),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(999),
                                              ),
                                              child: const Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    '产检指南 & B超估重',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w700,
                                                      color: Color(0xFF6B8FF5),
                                                    ),
                                                  ),
                                                  SizedBox(width: 3),
                                                  Icon(
                                                    CupertinoIcons.chevron_right,
                                                    size: 11,
                                                    color: Color(0xFF6B8FF5),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  TweenAnimationBuilder<double>(
                                    tween: Tween(begin: 0, end: progress.clamp(0.04, 1.0)),
                                    duration: const Duration(milliseconds: 550),
                                    curve: Curves.easeOutCubic,
                                    builder: (_, val, __) => SizedBox(
                                      width: 66,
                                      height: 66,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          CustomPaint(
                                            size: const Size(66, 66),
                                            painter: _CheckupRingPainter(val),
                                          ),
                                          Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                '$doneCount/$totalCount',
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w800,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              Text(
                                                '已完成',
                                                style: TextStyle(
                                                  fontSize: 9.5,
                                                  color: Colors.white.withAlpha(220),
                                                ),
                                              ),
                                            ],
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
                  );
                }),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                  itemCount: checkups.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = checkups[index];
                    final isCurrent = !item.isCompleted &&
                        (item.weekNumber >= currentWeek && item.weekNumber <= currentWeek + 3);

                    return SpringTap(
                      onTap: () => context.push('/checkups/${item.id}'),
                      child: GlassCard(
                        padding: const EdgeInsets.all(14),
                        radius: 20,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: isCurrent ? AppColors.heroGradient : null,
                              color: item.isCompleted
                                  ? AppColors.sageSoft
                                  : isCurrent
                                      ? null
                                      : AppColors.hazeSoft,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Text(
                              '${item.weekNumber}周',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                color: item.isCompleted
                                    ? AppColors.sageGreen
                                    : isCurrent
                                        ? Colors.white
                                        : AppColors.hazeBlue,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    StatusPill(
                                      text: item.isCompleted
                                          ? '已完成'
                                          : (isCurrent ? '近期' : '待进行'),
                                      textColor: item.isCompleted
                                          ? AppColors.sageGreen
                                          : isCurrent
                                              ? AppColors.primaryCoral
                                              : AppColors.textSecondary,
                                      bgColor: item.isCompleted
                                          ? AppColors.sageSoft
                                          : isCurrent
                                              ? AppColors.primarySoft
                                              : AppColors.surfaceTint,
                                    ),
                                  ],
                                ),
                                if (item.description.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    item.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    if (item.scheduledDate != null)
                                      Text(
                                        DateFormat('yyyy.MM.dd').format(item.scheduledDate!),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    if (item.reportImagePaths.isNotEmpty) ...[
                                      const SizedBox(width: 10),
                                      const Icon(CupertinoIcons.photo,
                                          size: 12, color: AppColors.primaryCoral),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${item.reportImagePaths.length}张报告',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.primaryCoral,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                    if (item.aiAnalysis != null) ...[
                                      const SizedBox(width: 8),
                                      const Icon(CupertinoIcons.sparkles,
                                          size: 12, color: AppColors.sageGreen),
                                      const SizedBox(width: 2),
                                      const Text(
                                        '已解读',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.sageGreen,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckupRingPainter extends CustomPainter {
  final double progress;
  _CheckupRingPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 8) / 2;
    final bgPaint = Paint()
      ..color = Colors.white.withAlpha(55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    final fgPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CheckupRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
