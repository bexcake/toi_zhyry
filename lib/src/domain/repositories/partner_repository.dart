import '../entities/booking_item.dart';
import '../entities/page_data.dart';
import '../entities/partner_application.dart';
import '../entities/review_item.dart';
import '../entities/review_summary.dart';
import '../entities/service_category.dart';
import '../entities/service_item.dart';
import '../entities/story_analytics.dart';
import '../entities/story_item.dart';

abstract class PartnerRepository {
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
  });

  Future<PartnerApplication?> getMyApplication();
}

abstract class PartnerServicesRepository {
  Future<List<ServiceCategory>> getCategories();

  Future<PageData<ServiceItem>> getMyServices({int page = 0, int size = 20});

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
  });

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
  });

  Future<String> deleteService(String serviceId);
}

abstract class PartnerBookingsRepository {
  Future<PageData<BookingItem>> getBookings({
    String? status,
    int page = 0,
    int size = 20,
  });

  Future<BookingItem> getBookingById(String bookingId);

  Future<BookingItem> confirmBooking(String bookingId);

  Future<BookingItem> rejectBooking(
    String bookingId, {
    String? rejectionReason,
  });

  Future<BookingItem> completeBooking(String bookingId);
}

abstract class PartnerReviewsRepository {
  Future<PageData<ReviewItem>> getServiceReviews(
    String serviceId, {
    String sort = 'NEW',
    int page = 0,
    int size = 20,
  });

  Future<ReviewSummary> getServiceSummary(String serviceId);
}

abstract class PartnerStoriesRepository {
  Future<StoryItem> createStory({
    required String serviceId,
    required String mediaUrl,
    required String mediaType,
    String? caption,
    required String paymentMethod,
  });

  Future<PageData<StoryItem>> getMyStories({int page = 0, int size = 20});

  Future<StoryAnalytics> getStoryAnalytics(String storyId);

  Future<String> deleteStory(String storyId);
}
