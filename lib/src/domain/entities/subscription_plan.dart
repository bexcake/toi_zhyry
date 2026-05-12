class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.price,
    required this.durationDays,
    required this.isFree,
    required this.status,
    required this.displayOrder,
  });

  final String id;
  final String name;
  final String slug;
  final String description;
  final double price;
  final int durationDays;
  final bool isFree;
  final String status;
  final int displayOrder;
}
