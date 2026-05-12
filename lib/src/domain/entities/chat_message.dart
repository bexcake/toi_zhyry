class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderFullName,
    required this.content,
    required this.attachmentUrls,
    required this.isRead,
    required this.readAt,
    required this.createdAt,
  });

  final String id;
  final String chatId;
  final String senderId;
  final String senderFullName;
  final String content;
  final List<String> attachmentUrls;
  final bool isRead;
  final DateTime? readAt;
  final DateTime? createdAt;
}
