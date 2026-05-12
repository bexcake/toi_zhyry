class StoryItem {
  const StoryItem({
    required this.id,
    required this.serviceId,
    required this.serviceName,
    required this.partnerId,
    required this.partnerCompanyName,
    required this.categoryId,
    required this.categoryName,
    required this.mediaUrl,
    required this.mediaType,
    required this.caption,
    required this.status,
    required this.paidAmount,
    required this.paymentMethod,
    required this.paymentId,
    required this.viewsCount,
    required this.expiresAt,
    required this.createdAt,
  });

  final String id;
  final String serviceId;
  final String serviceName;
  final String partnerId;
  final String partnerCompanyName;
  final String categoryId;
  final String categoryName;
  final String mediaUrl;
  final String mediaType;
  final String caption;
  final String status;
  final double paidAmount;
  final String paymentMethod;
  final String paymentId;
  final int viewsCount;
  final DateTime? expiresAt;
  final DateTime? createdAt;
}
