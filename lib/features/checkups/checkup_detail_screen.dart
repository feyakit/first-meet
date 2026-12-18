import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../core/models/models.dart';
import '../../core/services/ai_service.dart';
import '../../core/services/app_state.dart';
import '../../core/services/media_service.dart';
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
    final String path;
    try {
      final file = await _picker.pickImage(source: source, imageQuality: 80);
      if (file == null) return;
      path = await MediaService.persist(file.path);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('无法保存报告图片，请重试')),
        );
      }
      return;
    }
    if (!mounted) return;
    final updated = item.copyWith(
      reportImagePaths: [...item.reportImagePaths, path],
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
    if (mounted) setState(() => _analyzing = false);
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
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: Text('孕 ${item.weekNumber} 周产检')),
      body: AmbientMeshBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                            ),
                          ),
                          CupertinoSwitch(
                            value: item.isCompleted,
                            activeTrackColor: AppColors.sageGreen,
                            onChanged: (v) => ref
                                .read(bumpAppProvider.notifier)
                                .updateCheckup(item.copyWith(isCompleted: v)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.isCompleted ? '已完成本次产检' : '待完成（右侧开关可标记完成）',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 10),
                      Text(item.description,
                          style: const TextStyle(fontSize: 13, height: 1.5)),
                      const SizedBox(height: 12),
                      GestureDetector(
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
                              '产检日期：${item.scheduledDate != null ? DateFormat('yyyy.MM.dd').format(item.scheduledDate!) : '点击设置'}',
                          textColor: AppColors.primaryCoral,
                          bgColor: AppColors.primarySoft,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const SectionHeader(title: '报告存档与 AI 解读'),
                const SizedBox(height: 8),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickReport(item, ImageSource.camera),
                              icon: const Icon(CupertinoIcons.camera, size: 16),
                              label: const Text('拍照上传', style: TextStyle(fontSize: 13)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickReport(item, ImageSource.gallery),
                              icon: const Icon(CupertinoIcons.photo, size: 16),
                              label: const Text('相册选择', style: TextStyle(fontSize: 13)),
                            ),
                          ),
                        ],
                      ),
                      if (item.reportImagePaths.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 100,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: item.reportImagePaths.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 10),
                            itemBuilder: (_, idx) {
                              final path = item.reportImagePaths[idx];
                              final exists = File(path).existsSync();
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: exists
                                    ? Image.file(File(path),
                                        width: 100, height: 100, fit: BoxFit.cover)
                                    : Container(
                                        width: 100,
                                        height: 100,
                                        color: AppColors.surfaceTint,
                                        alignment: Alignment.center,
                                        child:
                                            const Text('已归档', style: TextStyle(fontSize: 11)),
                                      ),
                              );
                            },
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _analyzing ? null : () => _runAiAnalysis(item),
                          icon: _analyzing
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(CupertinoIcons.sparkles, size: 16),
                          label: Text(_analyzing ? 'AI 正在解读报告...' : 'AI 一键解读最新报告'),
                        ),
                      ),
                      if (item.aiAnalysis != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(160),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: SelectableText(
                            item.aiAnalysis!,
                            style: const TextStyle(fontSize: 13, height: 1.6),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const SectionHeader(title: '医生嘱咐与备注'),
                const SizedBox(height: 8),
                GlassCard(
                  child: Column(
                    children: [
                      TextField(
                        controller: _noteCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: '记录医生叮嘱、下次预约号或个人疑问...',
                        ),
                      ),
                      const SizedBox(height: 8),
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
        ),
      ),
    );
  }
}
