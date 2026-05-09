import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:swiftchat_app/models/chat_message.dart';
import 'package:swiftchat_app/models/conversation_preview.dart';
import 'package:swiftchat_app/models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static String getChatId(String userA, String userB) {
    final ids = [userA, userB]..sort();
    return ids.join('_');
  }

  Future<void> createUser(AppUser user) {
    return _firestore.collection('users').doc(user.uid).set(user.toMap());
  }

  Stream<AppUser?> userStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((snapshot) {
      return snapshot.exists ? AppUser.fromMap(snapshot.data()!) : null;
    });
  }

  Stream<List<AppUser>> usersStream(String currentUid) {
    return _firestore
        .collection('users')
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AppUser.fromMap(doc.data()))
              .where((user) => user.uid != currentUid)
              .toList(),
        );
  }

  Stream<List<ChatMessage>> chatMessagesStream(
    String currentUid,
    String otherUid,
  ) {
    final chatId = getChatId(currentUid, otherUid);
    return _firestore
        .collection('conversations')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ChatMessage.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<List<ConversationPreview>> conversationPreviewsStream(
    String currentUid,
  ) {
    return _firestore
        .collection('conversations')
        .where('participants', arrayContains: currentUid)
        .snapshots()
        .map((snapshot) {
          final previews = snapshot.docs
              .map((doc) => ConversationPreview.fromSnapshot(doc, currentUid))
              .toList();
          previews.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
          return previews;
        });
  }

  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    final participants = [senderId, receiverId]..sort();
    final chatId = getChatId(senderId, receiverId);
    final conversationRef = _firestore.collection('conversations').doc(chatId);
    final messageRef = conversationRef.collection('messages').doc();

    final messageData = {
      'senderId': senderId,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
      'participants': participants,
      'reactions': <String, String>{},
    };

    await _firestore.runTransaction((transaction) async {
      transaction.set(messageRef, messageData);
      transaction.set(conversationRef, {
        'participants': participants,
        'lastMessage': text,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  Future<void> setMessageReaction({
    required String currentUid,
    required String otherUid,
    required String messageId,
    required String emoji,
  }) async {
    final chatId = getChatId(currentUid, otherUid);
    final messageRef = _firestore
        .collection('conversations')
        .doc(chatId)
        .collection('messages')
        .doc(messageId);
    await messageRef.update({'reactions.$currentUid': emoji});
  }

  Future<void> clearMessageReaction({
    required String currentUid,
    required String otherUid,
    required String messageId,
  }) async {
    final chatId = getChatId(currentUid, otherUid);
    final messageRef = _firestore
        .collection('conversations')
        .doc(chatId)
        .collection('messages')
        .doc(messageId);
    await messageRef.update({'reactions.$currentUid': FieldValue.delete()});
  }
}
