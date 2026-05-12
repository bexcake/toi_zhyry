class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.isRead,
    required this.relatedEntityType,
    required this.relatedEntityId,
    required this.createdAt,
    required this.readAt,
  });

  final String id;
  final String type;
  final String title;
  final String message;
  final bool isRead;
  final String relatedEntityType;
  final String relatedEntityId;
  final DateTime? createdAt;
  final DateTime? readAt;
}
