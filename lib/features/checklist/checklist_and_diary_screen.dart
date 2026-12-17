import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bump_card.dart';

class ChecklistAndDiaryScreen extends ConsumerStatefulWidget {
  const ChecklistAndDiaryScreen({super.key});

  @override
  ConsumerState<ChecklistAndDiaryScreen> createState() => _ChecklistAndDiaryScreenState();
}

class _ChecklistAndDiaryScreenState extends ConsumerState<ChecklistAndDiaryScreen> {
  int _tabIndex = 0; // 0: 待产包清单, 1: 孕期日记
  String _selectedCategory = 'all';

  static const _categories = {
    'all': '全部',
    'docs': '入院证件',
    'mom': '妈妈用品',
    'baby': '宝宝用品',
    'dad': '爸爸必备',
  };

  Future<void> _showAddChecklistDialog() async {
    final titleCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    String cat = _selectedCategory == 'all' ? 'mom' : _selectedCategory;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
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
              const Text('添加待产包物品',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: ['docs', 'mom', 'baby', 'dad']
                    .map((k) => ChoiceChip(
                          label: Text(_categories[k]!),
                          selected: cat == k,
                          onSelected: (_) => setModalState(() => cat = k),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                autofocus: true,
                decoration: const InputDecoration(labelText: '物品名称'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: '数量'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    await ref.read(bumpAppProvider.notifier).addChecklistItem(
                          category: cat,
                          title: titleCtrl.text.trim(),
                          quantity: int.tryParse(qtyCtrl.text.trim()) ?? 1,
                        );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('添加到清单'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddDiaryDialog() async {
    final contentCtrl = TextEditingController();
    final picker = ImagePicker();
    final images = <String>[];

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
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
              const Text('写一篇孕期日记',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              TextField(
                controller: contentCtrl,
                maxLines: 4,
                autofocus: true,
                decoration: const InputDecoration(hintText: '记录今天的心情、胎动瞬间或孕肚变化...'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final f = await picker.pickImage(
                          source: ImageSource.gallery, imageQuality: 80);
                      if (f != null) {
                        setModalState(() => images.add(f.path));
                      }
                    },
                    icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                    label: Text(images.isEmpty ? '添加照片' : '已选 ${images.length} 张'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    if (contentCtrl.text.trim().isEmpty && images.isEmpty) return;
                    await ref.read(bumpAppProvider.notifier).addDiaryEntry(
                          content: contentCtrl.text.trim(),
                          imagePaths: images,
                        );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('保存日记'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(bumpAppProvider);
    final allItems = appState.checklist;
    final checkedCount = allItems.where((e) => e.isChecked).length;
    final visibleItems = _selectedCategory == 'all'
        ? allItems
        : allItems.where((e) => e.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('清单与时光'),
        actions: [
          IconButton(
            tooltip: '设置与双人同步',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tabIndex == 0 ? _showAddChecklistDialog : _showAddDiaryDialog,
        backgroundColor: AppColors.primaryCoral,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(_tabIndex == 0 ? '加物品' : '写日记'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('🎒 待产包清单')),
                  ButtonSegment(value: 1, label: Text('📖 孕期日记')),
                ],
                selected: {_tabIndex},
                onSelectionChanged: (s) => setState(() => _tabIndex = s.first),
              ),
            ),
          ),
          Expanded(
            child: _tabIndex == 0
                ? ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                    children: [
                      BumpCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('待产包准备进度',
                                    style: TextStyle(fontWeight: FontWeight.w700)),
                                Text(
                                  '$checkedCount / ${allItems.length}',
                                  style: const TextStyle(
                                    color: AppColors.sageGreen,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: allItems.isEmpty ? 0 : checkedCount / allItems.length,
                                minHeight: 8,
                                backgroundColor: AppColors.sageSoft,
                                valueColor:
                                    const AlwaysStoppedAnimation(AppColors.sageGreen),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _categories.entries
                              .map((e) => Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(e.value),
                                      selected: _selectedCategory == e.key,
                                      onSelected: (_) =>
                                          setState(() => _selectedCategory = e.key),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...visibleItems.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: BumpCard(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            child: CheckboxListTile(
                              value: item.isChecked,
                              activeColor: AppColors.sageGreen,
                              title: Text(
                                item.title,
                                style: TextStyle(
                                  decoration: item.isChecked
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: item.isChecked ? AppColors.textSecondary : null,
                                ),
                              ),
                              subtitle: Text(
                                '${_categories[item.category] ?? ''} · 数量 ${item.quantity}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              secondary: IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () => ref
                                    .read(bumpAppProvider.notifier)
                                    .deleteChecklistItem(item.id),
                              ),
                              onChanged: (_) => ref
                                  .read(bumpAppProvider.notifier)
                                  .toggleChecklistItem(item.id),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : appState.diaryEntries.isEmpty
                    ? const Center(
                        child: Text(
                          '还没有孕期日记，点击右下角记录第一篇吧 🌷',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
                        itemCount: appState.diaryEntries.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, idx) {
                          final entry = appState.diaryEntries[idx];
                          return BumpCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    StatusPill(
                                      text:
                                          '孕 ${entry.weekNumber} 周 · ${entry.authorRole == 'dad' ? '准爸爸' : '准妈妈'}',
                                      textColor: AppColors.primaryCoral,
                                      bgColor: AppColors.primarySoft,
                                    ),
                                    Text(
                                      DateFormat('MM月dd日 HH:mm').format(entry.createdAt),
                                      style: const TextStyle(
                                          fontSize: 12, color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                                if (entry.content.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Text(entry.content, style: const TextStyle(height: 1.5)),
                                ],
                                if (entry.imagePaths.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: entry.imagePaths.map((p) {
                                      final exists = File(p).existsSync();
                                      return ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: exists
                                            ? Image.file(
                                                File(p),
                                                width: 96,
                                                height: 96,
                                                fit: BoxFit.cover,
                                              )
                                            : Container(
                                                width: 96,
                                                height: 96,
                                                color: AppColors.borderWarm,
                                                alignment: Alignment.center,
                                                child: const Icon(Icons.image_outlined),
                                              ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
