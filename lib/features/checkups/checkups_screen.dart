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
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: GlassCard(
                  padding: const EdgeInsets.all(13),
                  radius: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('产检完成进度',
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                          Text(
                            '${checkups.where((e) => e.isCompleted).length} / ${checkups.length} 次',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.sageGreen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: checkups.isEmpty
                              ? 0
                              : checkups.where((e) => e.isCompleted).length / checkups.length,
                          minHeight: 5.5,
                          backgroundColor: AppColors.sageSoft,
                          valueColor: const AlwaysStoppedAnimation(AppColors.sageGreen),
                        ),
                      ),
                    ],
                  ),
                ),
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

                    return GlassCard(
                      onTap: () => context.push('/checkups/${item.id}'),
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
