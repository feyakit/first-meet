import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../core/models/models.dart';
import '../../core/services/ai_service.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bump_card.dart';

class CheckupDetailScreen extends ConsumerStatefulWidget {
  final String checkupId;
  const CheckupDetailScreen({super.key, required this.checkupId});

  @override
  ConsumerState<CheckupDetailScreen> createState() => _CheckupDetailScreenState();
}

class _CheckupDetailScreenState extends ConsumerState<CheckupDetailScreen> {
  final _picker = ImagePicker();
  final _aiService = AiService();
  final _noteCtrl = TextEditingController();
  bool _analyzing = false;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickReport(CheckupItem item, ImageSource source) async {
    final file = await _picker.pickImage(source: source, imageQuality: 80);
    if (file == null) return;
    final updated = item.copyWith(
      reportImagePaths: [...item.reportImagePaths, file.path],
    );
    await ref.read(bumpAppProvider.notifier).updateCheckup(updated);
  }

  Future<void> _runAiAnalysis(CheckupItem item) async {
    if (item.reportImagePaths.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先拍照或上传一张产检报告图片')),
      );
      return;
    }
    setState(() => _analyzing = true);
    final config = ref.read(bumpAppProvider).config;
    final result = await _aiService.analyzeCheckupReport(
      config: config,
      checkupTitle: item.title,
      imagePath: item.reportImagePaths.last,
    );
    await ref.read(bumpAppProvider.notifier).updateCheckup(
          item.copyWith(aiAnalysis: result),
        );
    if (mounted) {
      setState(() => _analyzing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final checkups = ref.watch(bumpAppProvider).checkups;
    final item = checkups.firstWhere(
      (c) => c.id == widget.checkupId,
      orElse: () => checkups.first,
    );

    if (_noteCtrl.text.isEmpty && (item.note ?? '').isNotEmpty) {
      _noteCtrl.text = item.note!;
    }

    return Scaffold(
      appBar: AppBar(title: Text('孕 ${item.weekNumber} 周产检详情')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BumpCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                        ),
                      ),
                      Switch(
                        value: item.isCompleted,
                        activeColor: AppColors.sageGreen,
                        onChanged: (v) => ref
                            .read(bumpAppProvider.notifier)
                            .updateCheckup(item.copyWith(isCompleted: v)),
                      ),
                    ],
                  ),
                  Text(
                    item.isCompleted ? '状态：已完成' : '状态：待完成（打开右侧开关即可标记完成）',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  Text(item.description, style: const TextStyle(height: 1.5)),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: item.scheduledDate ?? DateTime.now(),
                        firstDate: DateTime.now().subtract(const Duration(days: 300)),
                        lastDate: DateTime.now().add(const Duration(days: 300)),
                      );
                      if (picked != null) {
                        await ref
                            .read(bumpAppProvider.notifier)
                            .updateCheckup(item.copyWith(scheduledDate: picked));
                      }
                    },
                    child: StatusPill(
                      text:
                          '📅 产检日期：${item.scheduledDate != null ? DateFormat('yyyy-MM-dd').format(item.scheduledDate!) : '点击设置'}',
                      textColor: AppColors.primaryCoral,
                      bgColor: AppColors.primarySoft,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 报告上传与 AI 解读
            const SectionHeader(title: '📷 报告单存档 & AI 解读'),
            const SizedBox(height: 8),
            BumpCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickReport(item, ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_outlined, size: 18),
                          label: const Text('拍照上传'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickReport(item, ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_outlined, size: 18),
                          label: const Text('相册选择'),
                        ),
                      ),
                    ],
                  ),
                  if (item.reportImagePaths.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 110,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: item.reportImagePaths.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, idx) {
                          final path = item.reportImagePaths[idx];
                          final exists = File(path).existsSync();
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: exists
                                ? Image.file(
                                    File(path),
                                    width: 110,
                                    height: 110,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: 110,
                                    height: 110,
                                    color: AppColors.borderWarm,
                                    alignment: Alignment.center,
                                    child: const Text('图片已归档', style: TextStyle(fontSize: 11)),
                                  ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _analyzing ? null : () => _runAiAnalysis(item),
                      icon: _analyzing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.auto_awesome_rounded),
                      label: Text(_analyzing ? 'AI 正在解读报告...' : '✨ AI 一键解读最新报告'),
                    ),
                  ),
                  if (item.aiAnalysis != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.darkBg
                            : AppColors.bgCream,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: SelectableText(
                        item.aiAnalysis!,
                        style: const TextStyle(fontSize: 14, height: 1.6),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 医生嘱咐备注
            const SectionHeader(title: '📝 医生嘱咐与备注'),
            const SizedBox(height: 8),
            BumpCard(
              child: Column(
                children: [
                  TextField(
                    controller: _noteCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: '记录医生叮嘱、下次预约号或个人疑问...',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () async {
                        await ref
                            .read(bumpAppProvider.notifier)
                            .updateCheckup(item.copyWith(note: _noteCtrl.text.trim()));
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('备注已保存')),
                          );
                        }
                      },
                      child: const Text('保存备注'),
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
