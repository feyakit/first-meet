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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
            const Text('新增产检日程', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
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
      appBar: AppBar(
        title: const Text('产检时间轴 & 档案'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => _showAddCheckup(context, ref),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        itemCount: checkups.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = checkups[index];
          final isCurrent = !item.isCompleted &&
              (item.weekNumber >= currentWeek - 1 && item.weekNumber <= currentWeek + 2);

          return BumpCard(
            onTap: () => context.push('/checkups/${item.id}'),
            backgroundColor: isCurrent && Theme.of(context).brightness == Brightness.light
                ? AppColors.primarySoft
                : null,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: item.isCompleted
                            ? AppColors.sageSoft
                            : isCurrent
                                ? AppColors.primaryCoral
                                : AppColors.hazeSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '${item.weekNumber}周',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: item.isCompleted
                              ? AppColors.sageGreen
                              : isCurrent
                                  ? Colors.white
                                  : AppColors.hazeBlue,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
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
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          StatusPill(
                            text: item.isCompleted ? '已完成 ✓' : (isCurrent ? '近期产检' : '待进行'),
                            textColor: item.isCompleted
                                ? AppColors.sageGreen
                                : isCurrent
                                    ? AppColors.primaryCoral
                                    : AppColors.textSecondary,
                            bgColor: item.isCompleted
                                ? AppColors.sageSoft
                                : isCurrent
                                    ? Colors.white
                                    : AppColors.borderWarm,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (item.description.isNotEmpty)
                        Text(
                          item.description,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (item.scheduledDate != null)
                            Text(
                              '日期：${DateFormat('yyyy-MM-dd').format(item.scheduledDate!)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          if (item.reportImagePaths.isNotEmpty) ...[
                            const SizedBox(width: 10),
                            Text(
                              '📷 ${item.reportImagePaths.length}张报告',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.primaryCoral,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          if (item.aiAnalysis != null) ...[
                            const SizedBox(width: 8),
                            const Text(
                              '✨ 已AI解读',
                              style: TextStyle(
                                fontSize: 12,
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
    );
  }
}
