import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bump_card.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late TextEditingController _inviteCtrl;
  late TextEditingController _aiBaseUrlCtrl;
  late TextEditingController _aiApiKeyCtrl;
  late TextEditingController _aiModelCtrl;
  late TextEditingController _supabaseUrlCtrl;
  late TextEditingController _supabaseKeyCtrl;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    final c = ref.read(bumpAppProvider).config;
    _inviteCtrl = TextEditingController(text: c.inviteCode);
    _aiBaseUrlCtrl = TextEditingController(text: c.aiBaseUrl);
    _aiApiKeyCtrl = TextEditingController(text: c.aiApiKey);
    _aiModelCtrl = TextEditingController(text: c.aiModel);
    _supabaseUrlCtrl = TextEditingController(text: c.supabaseUrl);
    _supabaseKeyCtrl = TextEditingController(text: c.supabaseAnonKey);
  }

  @override
  void dispose() {
    _inviteCtrl.dispose();
    _aiBaseUrlCtrl.dispose();
    _aiApiKeyCtrl.dispose();
    _aiModelCtrl.dispose();
    _supabaseUrlCtrl.dispose();
    _supabaseKeyCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    final c = ref.read(bumpAppProvider).config;
    await ref.read(bumpAppProvider.notifier).updateConfig(
          c.copyWith(
            inviteCode: _inviteCtrl.text.trim().isEmpty
                ? 'XIAOMAN'
                : _inviteCtrl.text.trim().toUpperCase(),
            aiBaseUrl: _aiBaseUrlCtrl.text.trim(),
            aiApiKey: _aiApiKeyCtrl.text.trim(),
            aiModel: _aiModelCtrl.text.trim(),
            supabaseUrl: _supabaseUrlCtrl.text.trim(),
            supabaseAnonKey: _supabaseKeyCtrl.text.trim(),
          ),
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('配置已保存')),
      );
    }
  }

  void _applyAiPreset(String baseUrl, String model) {
    setState(() {
      _aiBaseUrlCtrl.text = baseUrl;
      _aiModelCtrl.text = model;
    });
  }

  Future<void> _pushCloud() async {
    await _saveSettings();
    setState(() => _syncing = true);
    final err = await ref.read(bumpAppProvider.notifier).pushToCloud();
    if (!mounted) return;
    setState(() => _syncing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(err ?? '已上传最新孕期数据到云端，伴侣可点击拉取同步')),
    );
  }

  Future<void> _pullCloud() async {
    await _saveSettings();
    setState(() => _syncing = true);
    final err = await ref.read(bumpAppProvider.notifier).pullFromCloud();
    if (!mounted) return;
    setState(() => _syncing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(err ?? '已从云端拉取伴侣最新数据')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(bumpAppProvider).config;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('设置与同步'),
        actions: [
          TextButton(onPressed: _saveSettings, child: const Text('保存')),
        ],
      ),
      body: AmbientMeshBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: '身份与外观'),
                const SizedBox(height: 8),
                GlassCard(
                  child: Column(
                    children: [
                      SoftSegmentedSwitch<String>(
                        items: const [('mom', '准妈妈视角'), ('dad', '准爸爸视角')],
                        selected: config.role,
                        onChanged: (role) {
                          ref.read(bumpAppProvider.notifier).updateConfig(
                                config.copyWith(
                                  role: role,
                                  nickname: role == 'mom' ? '准妈妈' : '准爸爸',
                                ),
                              );
                        },
                      ),
                      const Divider(height: 22),
                      Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('夜间深色模式',
                                    style: TextStyle(
                                        fontSize: 13.5, fontWeight: FontWeight.w600)),
                                SizedBox(height: 2),
                                Text('夜里数胎动、记宫缩更护眼',
                                    style: TextStyle(
                                        fontSize: 11.5, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          CupertinoSwitch(
                            value: config.darkMode,
                            activeTrackColor: AppColors.primaryCoral,
                            onChanged: (v) => ref
                                .read(bumpAppProvider.notifier)
                                .updateConfig(config.copyWith(darkMode: v)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                const SectionHeader(title: '自定义 AI 大模型（OpenAI 兼容）'),
                const SizedBox(height: 8),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _PresetPill(
                            label: 'OpenAI',
                            onTap: () =>
                                _applyAiPreset('https://api.openai.com/v1', 'gpt-4o-mini'),
                          ),
                          _PresetPill(
                            label: 'Gemini',
                            onTap: () => _applyAiPreset(
                              'https://generativelanguage.googleapis.com/v1beta/openai',
                              'gemini-2.5-flash',
                            ),
                          ),
                          _PresetPill(
                            label: 'DeepSeek',
                            onTap: () => _applyAiPreset(
                                'https://api.deepseek.com/v1', 'deepseek-chat'),
                          ),
                          _PresetPill(
                            label: '通义千问',
                            onTap: () => _applyAiPreset(
                              'https://dashscope.aliyuncs.com/compatible-mode/v1',
                              'qwen-vl-plus',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _aiBaseUrlCtrl,
                        decoration:
                            const InputDecoration(labelText: 'API Base URL', isDense: true),
                      ),
                      const SizedBox(height: 9),
                      TextField(
                        controller: _aiModelCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Model 模型名',
                          helperText: '拍照解读产检单请选择支持视觉识图的模型',
                          helperStyle: TextStyle(fontSize: 11),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 9),
                      TextField(
                        controller: _aiApiKeyCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'API Key', isDense: true),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                const SectionHeader(title: '夫妻双人云同步（Supabase）'),
                const SizedBox(height: 8),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '夫妻双方在安卓和 iOS 填入相同同步码与 Supabase 配置，即可随时上传/拉取同步全部孕期记录。',
                        style: TextStyle(
                            fontSize: 11.5, color: AppColors.textSecondary, height: 1.5),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _inviteCtrl,
                        decoration:
                            const InputDecoration(labelText: '家庭同步码', isDense: true),
                      ),
                      const SizedBox(height: 9),
                      TextField(
                        controller: _supabaseUrlCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Supabase Project URL',
                          hintText: 'https://xxxx.supabase.co',
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 9),
                      TextField(
                        controller: _supabaseKeyCtrl,
                        obscureText: true,
                        decoration:
                            const InputDecoration(labelText: 'Supabase Anon Key', isDense: true),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _syncing ? null : _pushCloud,
                              icon: const Icon(CupertinoIcons.cloud_upload, size: 16),
                              label: const Text('上传同步', style: TextStyle(fontSize: 13.5)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _syncing ? null : _pullCloud,
                              icon: const Icon(CupertinoIcons.cloud_download, size: 16),
                              label: const Text('拉取数据', style: TextStyle(fontSize: 13.5)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                const SectionHeader(title: '数据备份'),
                const SizedBox(height: 8),
                GlassCard(
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final jsonStr = ref.read(bumpAppProvider.notifier).exportAllAsJson();
                        await Clipboard.setData(ClipboardData(text: jsonStr));
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('已复制全部孕期数据 JSON 到剪贴板')),
                          );
                        }
                      },
                      icon: const Icon(CupertinoIcons.doc_on_clipboard, size: 16),
                      label: const Text('复制全部数据备份 (JSON)', style: TextStyle(fontSize: 13.5)),
                    ),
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

class _PresetPill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _PresetPill({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5.5),
        decoration: BoxDecoration(
          color: AppColors.primarySoft.withAlpha(190),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryCoral,
          ),
        ),
      ),
    );
  }
}
