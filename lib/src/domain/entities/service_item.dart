class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.partnerId,
    required this.partnerName,
    required this.categoryId,
    required this.categoryName,
    required this.name,
    required this.slug,
    required this.shortDescription,
    required this.fullDescription,
    required this.priceFrom,
    required this.priceTo,
    required this.priceType,
    required this.city,
    required this.address,
    required this.rating,
    required this.reviewsCount,
    required this.viewsCount,
    required this.bookingsCount,
    required this.thumbnail,
    required this.images,
    required this.isFavorite,
    required this.inCart,
  });

  final String id;
  final String partnerId;
  final String partnerName;
  final String categoryId;
  final String categoryName;
  final String name;
  final String slug;
  final String shortDescription;
  final String fullDescription;
  final double priceFrom;
  final double priceTo;
  final String priceType;
  final String city;
  final String address;
  final double rating;
  final int reviewsCount;
  final int viewsCount;
  final int bookingsCount;
  final String thumbnail;
  final List<String> images;
  final bool isFavorite;
  final bool inCart;

  String get primaryImage => thumbnail.isNotEmpty
      ? thumbnail
      : (images.isNotEmpty ? images.first : '');

  ServiceItem copyWith({bool? isFavorite, bool? inCart}) {
    return ServiceItem(
      id: id,
      partnerId: partnerId,
      partnerName: partnerName,
      categoryId: categoryId,
      categoryName: categoryName,
      name: name,
      slug: slug,
      shortDescription: shortDescription,
      fullDescription: fullDescription,
      priceFrom: priceFrom,
      priceTo: priceTo,
      priceType: priceType,
      city: city,
      address: address,
      rating: rating,
      reviewsCount: reviewsCount,
      viewsCount: viewsCount,
      bookingsCount: bookingsCount,
      thumbnail: thumbnail,
      images: images,
      isFavorite: isFavorite ?? this.isFavorite,
      inCart: inCart ?? this.inCart,
    );
  }
}
