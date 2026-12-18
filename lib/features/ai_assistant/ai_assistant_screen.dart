import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/models/models.dart';
import '../../core/services/ai_service.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bump_card.dart';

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
    '推荐一份今天的孕期三餐食谱',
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Column(
          children: [
            const Text('AI 孕期助手', style: TextStyle(fontSize: 15.5)),
            Text(
              '孕 ${config.currentWeek} 周+${config.currentDayRemainder} 天 · ${config.aiModel}',
              style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: '自定义模型',
            icon: const Icon(CupertinoIcons.slider_horizontal_3, size: 20),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: AmbientMeshBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: _messages.isEmpty
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(CupertinoIcons.sparkles,
                                      size: 18, color: AppColors.primaryCoral),
                                  SizedBox(width: 8),
                                  Text(
                                    '小满孕期陪伴助手',
                                    style: TextStyle(
                                        fontSize: 14.5, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                '有任何饮食禁忌、作息、产检或身体不适疑问，都可以直接问我，我会结合你的当前孕周给出温和、科学的参考。',
                                style: TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                    height: 1.55),
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _quickPrompts
                                    .map((q) => GestureDetector(
                                          onTap: () => _send(q),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 7),
                                            decoration: BoxDecoration(
                                              color: AppColors.primarySoft.withAlpha(190),
                                              borderRadius: BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              q,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.primaryCoral,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ))
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
                        itemCount: _messages.length + (_loading ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == _messages.length) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                  SizedBox(width: 10),
                                  Text('正在结合当前孕周思考中...',
                                      style: TextStyle(
                                          fontSize: 12.5, color: AppColors.textSecondary)),
                                ],
                              ),
                            );
                          }
                          final msg = _messages[index];
                          return Align(
                            alignment:
                                msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.of(context).size.width * 0.8,
                              ),
                              decoration: BoxDecoration(
                                gradient: msg.isUser ? AppColors.heroGradient : null,
                                color: msg.isUser
                                    ? null
                                    : (isDark
                                        ? AppColors.darkCard.withAlpha(200)
                                        : Colors.white.withAlpha(205)),
                                borderRadius: BorderRadius.circular(18),
                                border: msg.isUser
                                    ? null
                                    : Border.all(
                                        color: Colors.white.withAlpha(isDark ? 25 : 230),
                                      ),
                              ),
                              child: SelectableText(
                                msg.text,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: msg.isUser ? Colors.white : null,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkCard.withAlpha(200)
                            : Colors.white.withAlpha(205),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withAlpha(isDark ? 28 : 235),
                        ),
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
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(vertical: 8),
                              ),
                            ),
                          ),
                          IconButton(
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.primaryCoral,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _loading ? null : () => _send(_controller.text),
                            icon: const Icon(CupertinoIcons.arrow_up, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
