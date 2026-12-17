import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/models/models.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bump_card.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  String _role = 'mom';
  bool _useDueDate = false;
  DateTime _selectedDate = DateTime.now().subtract(const Duration(days: 120));
  final _babyNameController = TextEditingController(text: '小宝贝');
  final _heightController = TextEditingController(text: '162');
  final _weightController = TextEditingController(text: '52');
  final _inviteController = TextEditingController(text: 'MEET26');

  @override
  void dispose() {
    _babyNameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _inviteController.dispose();
    super.dispose();
  }

  DateTime get _computedLmp =>
      _useDueDate ? _selectedDate.subtract(const Duration(days: 280)) : _selectedDate;

  DateTime get _computedDue =>
      _useDueDate ? _selectedDate : _selectedDate.add(const Duration(days: 280));

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now.subtract(const Duration(days: 300)),
      lastDate: now.add(const Duration(days: 300)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit() async {
    final current = ref.read(bumpAppProvider).config;
    final config = current.copyWith(
      isInitialized: true,
      role: _role,
      nickname: _role == 'mom' ? '准妈妈' : '准爸爸',
      babyNickname: _babyNameController.text.trim().isEmpty
          ? '小宝贝'
          : _babyNameController.text.trim(),
      lmpDate: _computedLmp,
      dueDate: _computedDue,
      preHeightCm: double.tryParse(_heightController.text.trim()),
      preWeightKg: double.tryParse(_weightController.text.trim()),
      inviteCode: _inviteController.text.trim().isEmpty
          ? 'MEET26'
          : _inviteController.text.trim().toUpperCase(),
    );
    await ref.read(bumpAppProvider.notifier).completeOnboarding(config);
    if (mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('yyyy年MM月dd日');
    final previewConfig = PregnancyConfig(lmpDate: _computedLmp, dueDate: _computedDue);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              const Text(
                '欢迎来到初见 FirstMeet 🌸',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                '极简、温暖的私人孕期记录与双人陪伴空间',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 24),

              // 角色选择
              BumpCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('1. 选择你的角色',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _RoleTile(
                            emoji: '🤰',
                            label: '准妈妈',
                            selected: _role == 'mom',
                            onTap: () => setState(() => _role = 'mom'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _RoleTile(
                            emoji: '👨‍🍼',
                            label: '准爸爸',
                            selected: _role == 'dad',
                            onTap: () => setState(() => _role = 'dad'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 孕周设置
              BumpCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('2. 设置预产期 / 末次月经',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 12),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('末次月经')),
                        ButtonSegment(value: true, label: Text('已知预产期')),
                      ],
                      selected: {_useDueDate},
                      onSelectionChanged: (s) {
                        setState(() {
                          _useDueDate = s.first;
                          _selectedDate = _useDueDate
                              ? DateTime.now().add(const Duration(days: 160))
                              : DateTime.now().subtract(const Duration(days: 120));
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _useDueDate ? '预产期' : '末次月经第一天',
                              style: const TextStyle(color: AppColors.textSecondary),
                            ),
                            Text(
                              fmt.format(_selectedDate),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryCoral,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '当前计算：孕 ${previewConfig.currentWeek} 周 + ${previewConfig.currentDayRemainder} 天 · 预产期 ${fmt.format(_computedDue)}',
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 孕前信息与家庭邀请码
              BumpCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('3. 基础信息与双人空间',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _babyNameController,
                      decoration: const InputDecoration(labelText: '宝宝小名'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _heightController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: '孕前身高 (cm)'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _weightController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: '孕前体重 (kg)'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _inviteController,
                      decoration: const InputDecoration(
                        labelText: '家庭双人同步邀请码',
                        helperText: '夫妻双方填入相同邀请码并在设置页绑定 Supabase 即可云同步',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _submit,
                  child: const Text('开启孕期记录之旅'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleTile extends StatelessWidget {
  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RoleTile({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primaryCoral : AppColors.borderWarm,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.primaryCoral : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
