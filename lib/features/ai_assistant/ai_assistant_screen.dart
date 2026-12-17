import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/models/models.dart';
import '../../core/services/ai_service.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_theme.dart';

class AiAssistantScreen extends ConsumerStatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  ConsumerState<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends ConsumerState<AiAssistantScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _aiService = AiService();
  final List<ChatMessage> _messages = [];
  bool _loading = false;

  static const _quickPrompts = [
    '当前孕周有什么注意事项？',
    '孕妇可以喝咖啡或奶茶吗？',
    '最近晚上腿抽筋怎么缓解？',
    '帮我推荐一份今天的孕期三餐食谱',
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _loading) return;
    _controller.clear();

    setState(() {
      _messages.add(ChatMessage(
        id: const Uuid().v4(),
        isUser: true,
        text: trimmed,
        timestamp: DateTime.now(),
      ));
      _loading = true;
    });
    _scrollToBottom();

    final config = ref.read(bumpAppProvider).config;
    final reply = await _aiService.askPregnancyAssistant(
      config: config,
      history: _messages,
      question: trimmed,
    );

    if (!mounted) return;
    setState(() {
      _messages.add(ChatMessage(
        id: const Uuid().v4(),
        isUser: false,
        text: reply,
        timestamp: DateTime.now(),
      ));
      _loading = false;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(bumpAppProvider).config;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text('AI 孕期陪伴助手', style: TextStyle(fontSize: 16)),
            Text(
              '已注入上下文：孕 ${config.currentWeek} 周+${config.currentDayRemainder} 天 · ${config.aiModel}',
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: '自定义模型设置',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '你好呀 🌸 有任何饮食、作息、产检或不适症状疑问，都可以直接问我。',
                          style: TextStyle(fontSize: 15, height: 1.5),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          '试试快捷提问：',
                          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _quickPrompts
                              .map((q) => ActionChip(
                                    label: Text(q),
                                    backgroundColor: AppColors.primarySoft,
                                    onPressed: () => _send(q),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    itemCount: _messages.length + (_loading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              SizedBox(width: 10),
                              Text('正在结合当前孕周思考中...',
                                  style: TextStyle(color: AppColors.textSecondary)),
                            ],
                          ),
                        );
                      }
                      final msg = _messages[index];
                      return Align(
                        alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.82,
                          ),
                          decoration: BoxDecoration(
                            color: msg.isUser
                                ? AppColors.primaryCoral
                                : Theme.of(context).brightness == Brightness.dark
                                    ? AppColors.darkCard
                                    : AppColors.cardWhite,
                            borderRadius: BorderRadius.circular(16),
                            border: msg.isUser
                                ? null
                                : Border.all(color: AppColors.borderWarm),
                          ),
                          child: SelectableText(
                            msg.text,
                            style: TextStyle(
                              color: msg.isUser ? Colors.white : null,
                              height: 1.5,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: const Border(top: BorderSide(color: AppColors.borderWarm)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      decoration: const InputDecoration(
                        hintText: '输入问题（如：孕期能吃螃蟹吗？）',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: AppColors.primaryCoral),
                    onPressed: _loading ? null : () => _send(_controller.text),
                    icon: const Icon(Icons.send_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
