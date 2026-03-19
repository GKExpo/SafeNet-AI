import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../models/chat_message.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/pressable_button.dart';
import '../widgets/typing_indicator.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ApiService _apiService = ApiService();

  late List<ChatMessage> _messages;
  List<String> _suggestions = const [
    'Is this message safe?',
    'How to avoid scams?',
  ];
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _messages = [
      ChatMessage(
        id: 'welcome',
        content:
            'Share a message, link, or security question. I will explain the risk in plain language and suggest your safest next step.',
        isUser: false,
        createdAt: DateTime.now(),
      ),
    ];
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final value = (preset ?? _controller.text).trim();
    if (value.isEmpty) return;
    HapticFeedback.lightImpact();
    setState(() {
      _messages = [
        ..._messages,
        ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          content: value,
          isUser: true,
          createdAt: DateTime.now(),
        ),
      ];
      _isTyping = true;
      _controller.clear();
    });
    _scrollToEnd();
    try {
      final (reply, suggestions) = await _apiService.sendChat(value);
      if (!mounted) return;
      setState(() {
        _messages = [
          ..._messages,
          ChatMessage(
            id: '${DateTime.now().millisecondsSinceEpoch}_assistant',
            content: reply,
            isUser: false,
            createdAt: DateTime.now(),
          ),
        ];
        _suggestions = suggestions;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _messages = [
          ..._messages,
          ChatMessage(
            id: '${DateTime.now().millisecondsSinceEpoch}_assistant',
            content: error.message,
            isUser: false,
            createdAt: DateTime.now(),
          ),
        ];
      });
    } finally {
      if (mounted) {
        setState(() => _isTyping = false);
        _scrollToEnd();
      }
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 140,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _suggestions
                  .map(
                    (item) => ActionChip(
                      label: Text(item),
                      onPressed: () => _send(item),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
            itemCount: _messages.length + (_isTyping ? 1 : 0),
            itemBuilder: (context, index) {
              if (_isTyping && index == _messages.length) {
                return const Align(
                  alignment: Alignment.centerLeft,
                  child: TypingIndicator(),
                );
              }
              final message = _messages[index];
              final isUser = message.isUser;
              return Align(
                alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  constraints: const BoxConstraints(maxWidth: 320),
                  padding: const EdgeInsets.all(16),
                  decoration: AppTheme.softCardDecoration(
                    color: isUser ? AppTheme.primary : Colors.white,
                    radius: BorderRadius.circular(22),
                    shadows: [
                      BoxShadow(
                        color: (isUser ? AppTheme.primary : const Color(0xFFADC7BB))
                            .withOpacity(0.12),
                        blurRadius: 22,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.content,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: isUser ? Colors.white : AppTheme.textPrimary,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        DateFormat('h:mm a').format(message.createdAt),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: isUser
                                  ? Colors.white.withOpacity(0.8)
                                  : AppTheme.textMuted,
                              fontSize: 12,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: AppTheme.softCardDecoration(radius: BorderRadius.circular(24)),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    minLines: 1,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Ask about scams, phishing, or safe next steps...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 120,
                  child: PressableButton(
                    label: 'Send',
                    icon: Icons.arrow_upward_rounded,
                    onPressed: _isTyping ? null : _send,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

