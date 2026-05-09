import 'package:cloud_firestore/cloud_firestore.dart';

class ConversationPreview {
  final String id;
  final String otherUserId;
  final String lastMessage;
  final DateTime updatedAt;

  ConversationPreview({
    required this.id,
    required this.otherUserId,
    required this.lastMessage,
    required this.updatedAt,
  });

  factory ConversationPreview.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    String currentUid,
  ) {
    final data = snapshot.data() ?? {};
    final participants = List<String>.from(
      data['participants'] as List<dynamic>? ?? [],
    );
    final otherUserId = participants.firstWhere(
      (uid) => uid != currentUid,
      orElse: () => '',
    );
    return ConversationPreview(
      id: snapshot.id,
      otherUserId: otherUserId,
      lastMessage: data['lastMessage'] as String? ?? '',
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
