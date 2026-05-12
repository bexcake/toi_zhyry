import '../../domain/entities/service_item.dart';
import 'mapper_utils.dart';

class ServiceMapper {
  static ServiceItem fromJson(Map<String, dynamic> json) {
    return ServiceItem(
      id: readString(json['id']),
      partnerId: readString(json['partnerId']),
      partnerName: readString(json['partnerName']),
      categoryId: readString(json['categoryId']),
      categoryName: readString(json['categoryName']),
      name: readString(json['name']),
      slug: readString(json['slug']),
      shortDescription: readString(json['shortDescription']),
      fullDescription: readString(json['fullDescription']),
      priceFrom: readDouble(json['priceFrom']),
      priceTo: readDouble(json['priceTo']),
      priceType: readString(json['priceType']),
      city: readString(json['city']),
      address: readString(json['address']),
      rating: readDouble(json['rating']),
      reviewsCount: readInt(json['reviewsCount']),
      viewsCount: readInt(json['viewsCount']),
      bookingsCount: readInt(json['bookingsCount']),
      thumbnail: readString(json['thumbnail']),
      images: readStringList(json['images']),
      isFavorite: readBool(json['isFavorite']),
      inCart: readBool(json['inCart']),
    );
  }

  static List<ServiceItem> fromList(dynamic raw) {
    if (raw is! List) {
      return const [];
    }
    return raw
        .whereType<Map>()
        .map((item) => fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
