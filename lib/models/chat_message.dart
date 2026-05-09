import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final List<String> participants;
  final Map<String, String> reactions;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
    required this.participants,
    required this.reactions,
  });

  factory ChatMessage.fromMap(String id, Map<String, dynamic> data) {
    final timestamp = data['timestamp'];
    return ChatMessage(
      id: id,
      senderId: data['senderId'] as String,
      text: data['text'] as String,
      timestamp: timestamp is Timestamp ? timestamp.toDate() : DateTime.now(),
      participants: List<String>.from(data['participants'] as List<dynamic>),
      reactions: Map<String, String>.from(
        data['reactions'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'text': text,
      'timestamp': Timestamp.now(),
      'participants': participants,
      'reactions': reactions,
    };
  }
}
