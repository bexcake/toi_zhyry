class ChatPreview {
  const ChatPreview({
    required this.id,
    required this.userId,
    required this.userFullName,
    required this.partnerId,
    required this.partnerCompanyName,
    required this.partnerLogoUrl,
    required this.lastMessageContent,
    required this.lastMessageSenderId,
    required this.lastMessageAt,
    required this.unreadCount,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String userFullName;
  final String partnerId;
  final String partnerCompanyName;
  final String partnerLogoUrl;
  final String lastMessageContent;
  final String lastMessageSenderId;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final DateTime? createdAt;
}
