import 'package:flutter/material.dart';
import 'package:swiftchat_app/models/chat_message.dart';
import 'package:swiftchat_app/models/user_model.dart';
import 'package:swiftchat_app/services/firestore_service.dart';

class ChatProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;
  final AppUser currentUser;
  final AppUser otherUser;
  bool isSending = false;
  String? sendError;

  ChatProvider({
    required this.currentUser,
    required this.otherUser,
    FirestoreService? firestoreService,
  }) : _firestoreService = firestoreService ?? FirestoreService();

  Stream<List<ChatMessage>> get messagesStream {
    return _firestoreService.chatMessagesStream(currentUser.uid, otherUser.uid);
  }

  Future<bool> sendMessage(String text) async {
    if (text.trim().isEmpty) return false;
    isSending = true;
    sendError = null;
    notifyListeners();
    try {
      await _firestoreService.sendMessage(
        senderId: currentUser.uid,
        receiverId: otherUser.uid,
        text: text.trim(),
      );
      return true;
    } catch (err) {
      sendError = err.toString();
      return false;
    } finally {
      isSending = false;
      notifyListeners();
    }
  }

  Future<void> setReaction(String messageId, String emoji) {
    return _firestoreService.setMessageReaction(
      currentUid: currentUser.uid,
      otherUid: otherUser.uid,
      messageId: messageId,
      emoji: emoji,
    );
  }

  Future<void> clearReaction(String messageId) {
    return _firestoreService.clearMessageReaction(
      currentUid: currentUser.uid,
      otherUid: otherUser.uid,
      messageId: messageId,
    );
  }
}
