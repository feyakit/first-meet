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
  final _inviteController = TextEditingController(text: 'XIAOMAN');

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
          ? 'XIAOMAN'
          : _inviteController.text.trim().toUpperCase(),
    );
    await ref.read(bumpAppProvider.notifier).completeOnboarding(config);
    if (mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('yyyy.MM.dd');
    final previewConfig = PregnancyConfig(lmpDate: _computedLmp, dueDate: _computedDue);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'XIAOMAN BUMP',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.8,
                  color: AppColors.primaryCoral,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                '欢迎来到小满孕记',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              const Text(
                '小得盈满，记录十个月的温柔时光',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 20),

              // 角色选择
              BumpCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('1. 选择你的身份',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _RoleTile(
                            icon: Icons.favorite_outline_rounded,
                            label: '准妈妈',
                            selected: _role == 'mom',
                            onTap: () => setState(() => _role = 'mom'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _RoleTile(
                            icon: Icons.shield_outlined,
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
              const SizedBox(height: 12),

              // 孕周设置（使用高级软胶囊切换）
              BumpCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('2. 设置孕周基准',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                    const SizedBox(height: 12),
                    SoftSegmentedSwitch<bool>(
                      items: const [(false, '末次月经'), (true, '已知预产期')],
                      selected: _useDueDate,
                      onChanged: (v) {
                        setState(() {
                          _useDueDate = v;
                          _selectedDate = _useDueDate
                              ? DateTime.now().add(const Duration(days: 160))
                              : DateTime.now().subtract(const Duration(days: 120));
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _useDueDate ? '预产期' : '末次月经第一天',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  fmt.format(_selectedDate),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryCoral,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 14,
                                  color: AppColors.primaryCoral,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '当前孕 ${previewConfig.currentWeek} 周 ${previewConfig.currentDayRemainder} 天 · 预产期 ${fmt.format(_computedDue)}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 孕前信息与家庭邀请码
              BumpCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('3. 基础档案与双人空间',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _babyNameController,
                      decoration: const InputDecoration(labelText: '宝宝小名'),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _heightController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: '孕前身高 (cm)'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _weightController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: '孕前体重 (kg)'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _inviteController,
                      decoration: const InputDecoration(
                        labelText: '家庭双人同步码',
                        helperText: '夫妻双方填入相同同步码即可云端共享数据',
                        helperStyle: TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _submit,
                  child: const Text('开启小满孕记'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RoleTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.bgCream,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primaryCoral : AppColors.borderWarm,
            width: selected ? 1.4 : 0.8,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 24,
              color: selected ? AppColors.primaryCoral : AppColors.textSecondary,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.primaryCoral : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
