import '../../core/error/app_exception.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/phone_utils.dart';
import '../../domain/entities/booking_item.dart';
import '../../domain/entities/page_data.dart';
import '../../domain/entities/partner_application.dart';
import '../../domain/entities/review_item.dart';
import '../../domain/entities/review_summary.dart';
import '../../domain/entities/service_category.dart';
import '../../domain/entities/service_item.dart';
import '../../domain/entities/story_analytics.dart';
import '../../domain/entities/story_item.dart';
import '../../domain/repositories/partner_repository.dart';
import '../models/booking_mapper.dart';
import '../models/category_mapper.dart';
import '../models/page_mapper.dart';
import '../models/partner_application_mapper.dart';
import '../models/review_mapper.dart';
import '../models/review_summary_mapper.dart';
import '../models/service_mapper.dart';
import '../models/story_analytics_mapper.dart';
import '../models/story_mapper.dart';

class PartnerRepositoryImpl implements PartnerRepository {
  const PartnerRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<PartnerApplication?> getMyApplication() async {
    try {
      final data =
          await _client.getJson(
                '/api/v1/partner/my-application',
                authMode: AuthMode.required,
              )
              as Map<String, dynamic>;
      return PartnerApplicationMapper.fromJson(data);
    } on AppException catch (error) {
      if (error.statusCode == 404) {
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<PartnerApplication> submitApplication({
    required String bin,
    required String companyName,
    required String city,
    required String phone,
    required String email,
    required String description,
    required String address,
    String? region,
    String? whatsapp,
    String? telegram,
    String? instagram,
    String? website,
    String? logoUrl,
  }) async {
    final data =
        await _client.postJson(
              '/api/v1/partner/register',
              authMode: AuthMode.required,
              body: {
                'bin': bin.trim(),
                'companyName': companyName.trim(),
                'city': city.trim(),
                'phone': normalizeKzPhone(phone),
                'email': email.trim(),
                'description': description.trim(),
                'address': address.trim(),
                if (region?.trim().isNotEmpty == true) 'region': region!.trim(),
                if (whatsapp?.trim().isNotEmpty == true)
                  'whatsapp': normalizeKzPhone(whatsapp!),
                if (telegram?.trim().isNotEmpty == true)
                  'telegram': telegram!.trim(),
                if (instagram?.trim().isNotEmpty == true)
                  'instagram': instagram!.trim(),
                if (website?.trim().isNotEmpty == true)
                  'website': website!.trim(),
                if (logoUrl?.trim().isNotEmpty == true)
                  'logoUrl': logoUrl!.trim(),
              },
            )
            as Map<String, dynamic>;
    return PartnerApplicationMapper.fromJson(data);
  }
}

class PartnerServicesRepositoryImpl implements PartnerServicesRepository {
  const PartnerServicesRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<ServiceItem> createService({
    required String categoryId,
    required String name,
    required String shortDescription,
    required String fullDescription,
    required double priceFrom,
    required double priceTo,
    required String priceType,
    required String city,
    required String address,
    String? thumbnail,
    List<String>? imageUrls,
  }) async {
    final data =
        await _client.postJson(
              '/api/v1/partner/services',
              authMode: AuthMode.required,
              body: {
                'categoryId': categoryId,
                'name': name.trim(),
                'shortDescription': shortDescription.trim(),
                'fullDescription': fullDescription.trim(),
                'priceFrom': priceFrom,
                'priceTo': priceTo,
                'priceType': priceType.trim(),
                'city': city.trim(),
                'address': address.trim(),
                if (thumbnail?.trim().isNotEmpty == true)
                  'thumbnail': thumbnail!.trim(),
                'imageUrls': imageUrls ?? const <String>[],
                'images': imageUrls ?? const <String>[],
              },
            )
            as Map<String, dynamic>;
    return ServiceMapper.fromJson(data);
  }

  @override
  Future<String> deleteService(String serviceId) async {
    final data =
        await _client.deleteJson(
              '/api/v1/partner/services/$serviceId',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return data['message']?.toString() ?? 'Услуга удалена';
  }

  @override
  Future<List<ServiceCategory>> getCategories() async {
    final data =
        await _client.getJson(
              '/api/v1/services/categories',
              authMode: AuthMode.optional,
            )
            as List<dynamic>;
    return data
        .whereType<Map>()
        .map((item) => CategoryMapper.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  @override
  Future<PageData<ServiceItem>> getMyServices({
    int page = 0,
    int size = 20,
  }) async {
    final data =
        await _client.getJson(
              '/api/v1/partner/services',
              query: {'page': '$page', 'size': '$size'},
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return PageMapper.fromJson<ServiceItem>(data, ServiceMapper.fromJson);
  }

  @override
  Future<ServiceItem> updateService({
    required String serviceId,
    required String name,
    required String shortDescription,
    required String fullDescription,
    required double priceFrom,
    required double priceTo,
    required String priceType,
    required String city,
    required String address,
    String? thumbnail,
    List<String>? imageUrls,
    bool? isActive,
  }) async {
    final data =
        await _client.putJson(
              '/api/v1/partner/services/$serviceId',
              authMode: AuthMode.required,
              body: {
                'name': name.trim(),
                'shortDescription': shortDescription.trim(),
                'fullDescription': fullDescription.trim(),
                'priceFrom': priceFrom,
                'priceTo': priceTo,
                'priceType': priceType.trim(),
                'city': city.trim(),
                'address': address.trim(),
                if (thumbnail?.trim().isNotEmpty == true)
                  'thumbnail': thumbnail!.trim(),
                'imageUrls': imageUrls ?? const <String>[],
                'images': imageUrls ?? const <String>[],
                if (isActive != null) 'isActive': isActive,
              },
            )
            as Map<String, dynamic>;
    return ServiceMapper.fromJson(data);
  }
}

class PartnerBookingsRepositoryImpl implements PartnerBookingsRepository {
  const PartnerBookingsRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<BookingItem> completeBooking(String bookingId) async {
    final data =
        await _client.patchJson(
              '/api/v1/partner/bookings/$bookingId/complete',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return BookingMapper.fromJson(data);
  }

  @override
  Future<BookingItem> confirmBooking(String bookingId) async {
    final data =
        await _client.patchJson(
              '/api/v1/partner/bookings/$bookingId/confirm',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return BookingMapper.fromJson(data);
  }

  @override
  Future<BookingItem> getBookingById(String bookingId) async {
    final data =
        await _client.getJson(
              '/api/v1/partner/bookings/$bookingId',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return BookingMapper.fromJson(data);
  }

  @override
  Future<PageData<BookingItem>> getBookings({
    String? status,
    int page = 0,
    int size = 20,
  }) async {
    final data =
        await _client.getJson(
              '/api/v1/partner/bookings',
              query: {'page': '$page', 'size': '$size', 'status': status},
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return PageMapper.fromJson<BookingItem>(data, BookingMapper.fromJson);
  }

  @override
  Future<BookingItem> rejectBooking(
    String bookingId, {
    String? rejectionReason,
  }) async {
    final data =
        await _client.patchJson(
              '/api/v1/partner/bookings/$bookingId/reject',
              authMode: AuthMode.required,
              body: {
                if (rejectionReason?.trim().isNotEmpty == true)
                  'rejectionReason': rejectionReason!.trim(),
              },
            )
            as Map<String, dynamic>;
    return BookingMapper.fromJson(data);
  }
}

class PartnerReviewsRepositoryImpl implements PartnerReviewsRepository {
  const PartnerReviewsRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<PageData<ReviewItem>> getServiceReviews(
    String serviceId, {
    String sort = 'NEW',
    int page = 0,
    int size = 20,
  }) async {
    final data =
        await _client.getJson(
              '/api/v1/partner/reviews/service/$serviceId',
              query: {'sort': sort, 'page': '$page', 'size': '$size'},
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return PageMapper.fromJson<ReviewItem>(data, ReviewMapper.fromJson);
  }

  @override
  Future<ReviewSummary> getServiceSummary(String serviceId) async {
    final data =
        await _client.getJson(
              '/api/v1/partner/reviews/service/$serviceId/summary',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return ReviewSummaryMapper.fromJson(data);
  }
}

class PartnerStoriesRepositoryImpl implements PartnerStoriesRepository {
  const PartnerStoriesRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<StoryItem> createStory({
    required String serviceId,
    required String mediaUrl,
    required String mediaType,
    String? caption,
    required String paymentMethod,
  }) async {
    final data =
        await _client.postJson(
              '/api/v1/partner/stories',
              authMode: AuthMode.required,
              body: {
                'serviceId': serviceId,
                'mediaUrl': mediaUrl.trim(),
                'mediaType': mediaType,
                if (caption?.trim().isNotEmpty == true)
                  'caption': caption!.trim(),
                'paymentMethod': paymentMethod,
              },
            )
            as Map<String, dynamic>;
    return StoryMapper.fromJson(data);
  }

  @override
  Future<String> deleteStory(String storyId) async {
    final data =
        await _client.deleteJson(
              '/api/v1/partner/stories/$storyId',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return data['message']?.toString() ?? 'Сторис удалена';
  }

  @override
  Future<StoryAnalytics> getStoryAnalytics(String storyId) async {
    final data =
        await _client.getJson(
              '/api/v1/partner/stories/$storyId/analytics',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return StoryAnalyticsMapper.fromJson(data);
  }

  @override
  Future<PageData<StoryItem>> getMyStories({
    int page = 0,
    int size = 20,
  }) async {
    final data =
        await _client.getJson(
              '/api/v1/partner/stories',
              query: {'page': '$page', 'size': '$size'},
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return PageMapper.fromJson<StoryItem>(data, StoryMapper.fromJson);
  }
}
