import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:swiftchat_app/models/chat_message.dart';
import 'package:swiftchat_app/models/user_model.dart';
import 'package:swiftchat_app/providers/auth_provider.dart';
import 'package:swiftchat_app/providers/chat_provider.dart';
import 'package:swiftchat_app/utils/app_theme.dart';
import 'package:swiftchat_app/utils/validators.dart';
import 'package:swiftchat_app/widgets/chat_bubble.dart';

class ChatScreen extends StatefulWidget {
  final AppUser otherUser;

  const ChatScreen({super.key, required this.otherUser});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  int _lastMessageCount = 0;
  static const List<String> _quickEmojis = [
    '😀',
    '😂',
    '😍',
    '👍',
    '🔥',
    '🎉',
    '😮',
    '😢',
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUser = authProvider.currentUser;

    if (currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return ChangeNotifierProvider<ChatProvider>(
      create: (_) =>
          ChatProvider(currentUser: currentUser, otherUser: widget.otherUser),
      child: Consumer<ChatProvider>(
        builder: (context, chatProvider, child) {
          return Scaffold(
            body: FuturisticBackground(
              child: SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back_ios_new_rounded),
                          ),
                          CircleAvatar(
                            backgroundColor: AppColors.accent,
                            child: Text(
                              widget.otherUser.name.isEmpty
                                  ? '?'
                                  : widget.otherUser.name[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.otherUser.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Text(
                                  'Online',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: StreamBuilder<List<ChatMessage>>(
                        stream: chatProvider.messagesStream,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (snapshot.hasError) {
                            return Center(
                              child: Text(
                                'Unable to load messages.\n${snapshot.error}',
                                textAlign: TextAlign.center,
                              ),
                            );
                          }
                          final messages = snapshot.data ?? [];
                          if (messages.length != _lastMessageCount) {
                            _lastMessageCount = messages.length;
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              _scrollToBottom();
                            });
                          }
                          if (messages.isEmpty) {
                            return const Center(
                              child: Text('No messages yet. Say hello!'),
                            );
                          }
                          return ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.only(top: 10, bottom: 16),
                            reverse: true,
                            itemCount: messages.length,
                            itemBuilder: (context, index) {
                              final message = messages[index];
                              final isMe = message.senderId == currentUser.uid;
                              return ChatBubble(
                                message: message,
                                isMe: isMe,
                                reactions: message.reactions,
                                onTap: () => _showReactionPicker(
                                  chatProvider,
                                  message.id,
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                      decoration: BoxDecoration(
                        color: AppColors.panel.withAlpha(220),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white.withAlpha(16)),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: _showComposerEmojis,
                              icon: const Icon(
                                Icons.emoji_emotions_outlined,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Expanded(
                              child: TextFormField(
                                controller: _messageController,
                                validator: Validators.validateMessage,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                decoration: const InputDecoration(
                                  hintText: 'Type a message',
                                  fillColor: Colors.transparent,
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: chatProvider.isSending
                                  ? null
                                  : () async {
                                      if (_formKey.currentState!.validate()) {
                                        final text = _messageController.text;
                                        final sent = await chatProvider
                                            .sendMessage(text);
                                        if (sent) {
                                          _messageController.clear();
                                          _scrollToBottom();
                                        } else if (mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                chatProvider.sendError ??
                                                    'Unable to send message.',
                                              ),
                                            ),
                                          );
                                        }
                                      }
                                    },
                              child: Container(
                                height: 46,
                                width: 46,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.accent,
                                      AppColors.accent2,
                                    ],
                                  ),
                                ),
                                child: const Icon(
                                  Icons.send_rounded,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showComposerEmojis() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.panel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _quickEmojis
                .map(
                  (emoji) => GestureDetector(
                    onTap: () {
                      _messageController.text =
                          '${_messageController.text}$emoji';
                      _messageController.selection = TextSelection.fromPosition(
                        TextPosition(offset: _messageController.text.length),
                      );
                      Navigator.of(context).pop();
                      setState(() {});
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.panelSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 24)),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  void _showReactionPicker(ChatProvider chatProvider, String messageId) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.panel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ..._quickEmojis.map(
                (emoji) => GestureDetector(
                  onTap: () async {
                    await chatProvider.setReaction(messageId, emoji);
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.panelSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(emoji, style: const TextStyle(fontSize: 24)),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () async {
                  await chatProvider.clearReaction(messageId);
                  Navigator.of(context).pop();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.panelSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text('Clear reaction'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }
}
