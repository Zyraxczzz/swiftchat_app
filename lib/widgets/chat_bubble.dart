import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:swiftchat_app/models/chat_message.dart';
import 'package:swiftchat_app/utils/app_theme.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;
  final Map<String, String> reactions;
  final VoidCallback? onTap;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.reactions,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bubbleColor = isMe ? AppColors.accent : AppColors.panelSoft;
    final textColor = isMe ? Colors.white : AppColors.textPrimary;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.76,
              ),
              margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isMe ? 18 : 5),
                  bottomRight: Radius.circular(isMe ? 5 : 18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: isMe
                        ? AppColors.accent.withAlpha(70)
                        : Colors.black.withAlpha(35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: isMe
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 15,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    DateFormat('h:mm a').format(message.timestamp),
                    style: TextStyle(
                      color: textColor.withAlpha(180),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            if (reactions.isNotEmpty)
              Positioned(
                right: isMe ? 6 : null,
                left: isMe ? null : 6,
                bottom: -7,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.panel,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white.withAlpha(20)),
                  ),
                  child: Text(
                    reactions.values.join(' '),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
