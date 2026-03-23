// lib/features/chatbot/models/chat_message.dart

class ChatMessage {
  final int? id;
  final String text;
  final bool isUser;
  final DateTime createdAt;

  const ChatMessage({
    this.id,
    required this.text,
    required this.isUser,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'text': text,
        'is_user': isUser ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };

  factory ChatMessage.fromMap(Map<String, dynamic> map) => ChatMessage(
        id: map['id'] as int?,
        text: map['text'] as String,
        isUser: (map['is_user'] as int) == 1,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
