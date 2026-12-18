import 'package:flutter/cupertino.dart';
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
      backgroundColor: Colors.transparent,
      body: AmbientMeshBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'XIAOMAN BUMP',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.0,
                    color: AppColors.primaryCoral,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '欢迎来到小满孕记',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                const Text(
                  '小得盈满，记录十个月的温柔时光',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                ),
                const SizedBox(height: 16),

                // 一体化毛玻璃建档面板
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  radius: 24,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('选择你的身份',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _RoleTile(
                              icon: CupertinoIcons.heart,
                              label: '准妈妈',
                              selected: _role == 'mom',
                              onTap: () => setState(() => _role = 'mom'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _RoleTile(
                              icon: CupertinoIcons.shield,
                              label: '准爸爸',
                              selected: _role == 'dad',
                              onTap: () => setState(() => _role = 'dad'),
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Divider(height: 1),
                      ),
                      const Text('设置孕周基准',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                      const SizedBox(height: 10),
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
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(13),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft.withAlpha(190),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _useDueDate ? '预产期' : '末次月经第一天',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    fmt.format(_selectedDate),
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryCoral,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  const Icon(
                                    CupertinoIcons.calendar,
                                    size: 14,
                                    color: AppColors.primaryCoral,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '当前孕 ${previewConfig.currentWeek} 周+${previewConfig.currentDayRemainder} 天 · 预产期 ${fmt.format(_computedDue)}',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Divider(height: 1),
                      ),
                      const Text('基础档案与双人同步',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _babyNameController,
                        decoration: const InputDecoration(labelText: '宝宝小名', isDense: true),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _heightController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(decimal: true),
                              decoration:
                                  const InputDecoration(labelText: '孕前身高 (cm)', isDense: true),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: TextField(
                              controller: _weightController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(decimal: true),
                              decoration:
                                  const InputDecoration(labelText: '孕前体重 (kg)', isDense: true),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      TextField(
                        controller: _inviteController,
                        decoration: const InputDecoration(
                          labelText: '家庭双人同步码',
                          isDense: true,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: AppColors.heroGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryCoral.withAlpha(70),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: _submit,
                    child: const Text('开启小满孕记'),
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
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryCoral.withAlpha(24)
              : Colors.white.withAlpha(130),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primaryCoral : AppColors.borderWarm,
            width: selected ? 1.2 : 0.8,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? AppColors.primaryCoral : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.primaryCoral : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
