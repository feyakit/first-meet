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
      SnackBar(content: Text(err ?? '已上传最新孕期数据到云端，伴侣可点击拉取同步 ✅')),
    );
  }

  Future<void> _pullCloud() async {
    await _saveSettings();
    setState(() => _syncing = true);
    final err = await ref.read(bumpAppProvider.notifier).pullFromCloud();
    if (!mounted) return;
    setState(() => _syncing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(err ?? '已从云端拉取伴侣最新数据 ✅')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(bumpAppProvider).config;

    return Scaffold(
      appBar: AppBar(
        title: const Text('设置 · 双人同步与自定义 AI'),
        actions: [
          TextButton(onPressed: _saveSettings, child: const Text('保存')),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 角色与外观
            const SectionHeader(title: '👤 角色与外观'),
            const SizedBox(height: 8),
            BumpCard(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('当前视角', style: TextStyle(fontWeight: FontWeight.w600)),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'mom', label: Text('准妈妈')),
                          ButtonSegment(value: 'dad', label: Text('准爸爸')),
                        ],
                        selected: {config.role},
                        onSelectionChanged: (s) {
                          final role = s.first;
                          ref.read(bumpAppProvider.notifier).updateConfig(
                                config.copyWith(
                                  role: role,
                                  nickname: role == 'mom' ? '准妈妈' : '准爸爸',
                                ),
                              );
                        },
                      ),
                    ],
                  ),
                  const Divider(height: 22),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('夜间深色模式'),
                    subtitle: const Text('夜里数胎动、记宫缩更护眼'),
                    value: config.darkMode,
                    onChanged: (v) => ref
                        .read(bumpAppProvider.notifier)
                        .updateConfig(config.copyWith(darkMode: v)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 自定义大模型配置
            const SectionHeader(title: '✨ 自定义 AI 大模型（OpenAI 兼容）'),
            const SizedBox(height: 8),
            BumpCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '一键填入常用预设（支持任意兼容 OpenAI 接口的中转站）：',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ActionChip(
                        label: const Text('OpenAI'),
                        onPressed: () => _applyAiPreset(
                          'https://api.openai.com/v1',
                          'gpt-4o-mini',
                        ),
                      ),
                      ActionChip(
                        label: const Text('Gemini'),
                        onPressed: () => _applyAiPreset(
                          'https://generativelanguage.googleapis.com/v1beta/openai',
                          'gemini-2.5-flash',
                        ),
                      ),
                      ActionChip(
                        label: const Text('DeepSeek'),
                        onPressed: () => _applyAiPreset(
                          'https://api.deepseek.com/v1',
                          'deepseek-chat',
                        ),
                      ),
                      ActionChip(
                        label: const Text('通义千问'),
                        onPressed: () => _applyAiPreset(
                          'https://dashscope.aliyuncs.com/compatible-mode/v1',
                          'qwen-vl-plus',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _aiBaseUrlCtrl,
                    decoration: const InputDecoration(labelText: 'API Base URL'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _aiModelCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Model 模型名',
                      helperText: '如需拍照解读产检单，请选择支持视觉识图的模型',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _aiApiKeyCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'API Key'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Supabase 双人云同步
            const SectionHeader(title: '☁️ 夫妻双人云同步（Supabase）'),
            const SizedBox(height: 8),
            BumpCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '夫妻双方在安卓和 iOS 填入相同的家庭邀请码与 Supabase 配置，即可随时上传/拉取同步全部孕期记录。',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _inviteCtrl,
                    decoration: const InputDecoration(labelText: '家庭邀请码（如 XIAOMAN）'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _supabaseUrlCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Supabase Project URL',
                      hintText: 'https://xxxx.supabase.co',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _supabaseKeyCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Supabase Anon Key'),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _syncing ? null : _pushCloud,
                          icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                          label: const Text('上传同步'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _syncing ? null : _pullCloud,
                          icon: const Icon(Icons.cloud_download_outlined, size: 18),
                          label: const Text('拉取伴侣数据'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 数据备份
            const SectionHeader(title: '📦 数据备份'),
            const SizedBox(height: 8),
            BumpCard(
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final jsonStr = ref.read(bumpAppProvider.notifier).exportAllAsJson();
                    await Clipboard.setData(ClipboardData(text: jsonStr));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('已将全部孕期数据 JSON 复制到剪贴板')),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy_all_rounded, size: 18),
                  label: const Text('复制全部数据备份 (JSON)'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
