class AdminReviewItem {
  const AdminReviewItem({
    required this.id,
    required this.bookingId,
    required this.userId,
    required this.userFullName,
    required this.serviceId,
    required this.serviceName,
    required this.partnerId,
    required this.partnerCompanyName,
    required this.rating,
    required this.comment,
    required this.imageUrls,
    required this.createdAt,
    required this.isVisible,
  });

  final String id;
  final String bookingId;
  final String userId;
  final String userFullName;
  final String serviceId;
  final String serviceName;
  final String partnerId;
  final String partnerCompanyName;
  final int rating;
  final String comment;
  final List<String> imageUrls;
  final DateTime? createdAt;
  final bool isVisible;
}
