import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bump_card.dart';

class EmergencyCardScreen extends ConsumerStatefulWidget {
  const EmergencyCardScreen({super.key});

  @override
  ConsumerState<EmergencyCardScreen> createState() => _EmergencyCardScreenState();
}

class _EmergencyCardScreenState extends ConsumerState<EmergencyCardScreen> {
  late TextEditingController _hospitalCtrl;
  late TextEditingController _hospitalPhoneCtrl;
  late TextEditingController _partnerPhoneCtrl;
  late TextEditingController _bloodCtrl;
  late TextEditingController _allergyCtrl;

  @override
  void initState() {
    super.initState();
    final c = ref.read(bumpAppProvider).config;
    _hospitalCtrl = TextEditingController(text: c.hospitalName);
    _hospitalPhoneCtrl = TextEditingController(text: c.hospitalPhone);
    _partnerPhoneCtrl = TextEditingController(text: c.partnerPhone);
    _bloodCtrl = TextEditingController(text: c.bloodType);
    _allergyCtrl = TextEditingController(text: c.allergies);
  }

  @override
  void dispose() {
    _hospitalCtrl.dispose();
    _hospitalPhoneCtrl.dispose();
    _partnerPhoneCtrl.dispose();
    _bloodCtrl.dispose();
    _allergyCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final c = ref.read(bumpAppProvider).config;
    await ref.read(bumpAppProvider.notifier).updateConfig(
          c.copyWith(
            hospitalName: _hospitalCtrl.text.trim(),
            hospitalPhone: _hospitalPhoneCtrl.text.trim(),
            partnerPhone: _partnerPhoneCtrl.text.trim(),
            bloodType: _bloodCtrl.text.trim(),
            allergies: _allergyCtrl.text.trim().isEmpty ? '无' : _allergyCtrl.text.trim(),
          ),
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('住院紧急联系卡已保存')),
      );
    }
  }

  Future<void> _copyText(String label, String value) async {
    if (value.trim().isEmpty) return;
    await Clipboard.setData(ClipboardData(text: value.trim()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已复制$label：$value')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(bumpAppProvider).config;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('住院紧急联系卡'),
        actions: [
          TextButton(onPressed: _save, child: const Text('保存')),
        ],
      ),
      body: AmbientMeshBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  radius: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.alertSoft,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(CupertinoIcons.phone_fill,
                                size: 18, color: AppColors.alertRed),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('孕晚期急救速览',
                                    style: TextStyle(
                                        fontSize: 14.5, fontWeight: FontWeight.w700)),
                                Text(
                                  '当前孕 ${config.currentWeek} 周+${config.currentDayRemainder} 天 · 血型 ${config.bloodType.isEmpty ? "待填" : config.bloodType}',
                                  style: const TextStyle(
                                      fontSize: 11.5, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _hospitalCtrl,
                        decoration: const InputDecoration(
                          labelText: '建档 / 分娩医院名称',
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _hospitalPhoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: '产科急诊电话',
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: '复制号码',
                            icon: const Icon(CupertinoIcons.doc_on_doc,
                                size: 18, color: AppColors.primaryCoral),
                            onPressed: () =>
                                _copyText('产科急诊电话', _hospitalPhoneCtrl.text),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _partnerPhoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: '伴侣 / 紧急联系人电话',
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: '复制号码',
                            icon: const Icon(CupertinoIcons.doc_on_doc,
                                size: 18, color: AppColors.primaryCoral),
                            onPressed: () =>
                                _copyText('紧急联系人电话', _partnerPhoneCtrl.text),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _bloodCtrl,
                              decoration: const InputDecoration(
                                labelText: '血型（如 O型 Rh+）',
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: TextField(
                              controller: _allergyCtrl,
                              decoration: const InputDecoration(
                                labelText: '药物过敏史',
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _save,
                          child: const Text('保存紧急联系卡'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const SectionHeader(title: '什么情况需要立刻去医院？'),
                const SizedBox(height: 8),
                const GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _WarningBullet(text: '破水（羊水清亮或微黄流出，不受控制）— 请立即平躺前往医院。'),
                      SizedBox(height: 8),
                      _WarningBullet(text: '规律宫缩达到 5-1-1（间隔约 5 分钟、持续约 1 分钟、持续 1 小时）。'),
                      SizedBox(height: 8),
                      _WarningBullet(text: '阴道鲜红色出血量超过平时月经量，或伴随持续剧烈腹痛。'),
                      SizedBox(height: 8),
                      _WarningBullet(text: '胎动明显减少（如 1 小时不足 3 次）或突然异常剧烈后不动。'),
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

class _WarningBullet extends StatelessWidget {
  final String text;
  const _WarningBullet({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 3),
          child: Icon(CupertinoIcons.circle_fill, size: 6, color: AppColors.alertRed),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12.5, height: 1.45, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}
