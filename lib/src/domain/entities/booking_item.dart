class BookingItem {
  const BookingItem({
    required this.id,
    required this.serviceId,
    required this.serviceName,
    required this.serviceCategory,
    required this.serviceThumbnail,
    required this.partnerId,
    required this.partnerCompanyName,
    required this.eventDate,
    required this.eventTime,
    required this.status,
    required this.notes,
    required this.guestsCount,
    required this.totalPrice,
    required this.createdAt,
  });

  final String id;
  final String serviceId;
  final String serviceName;
  final String serviceCategory;
  final String serviceThumbnail;
  final String partnerId;
  final String partnerCompanyName;
  final String eventDate;
  final String eventTime;
  final String status;
  final String notes;
  final int guestsCount;
  final double totalPrice;
  final DateTime? createdAt;
}
