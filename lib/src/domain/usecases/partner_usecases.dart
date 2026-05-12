import '../entities/booking_item.dart';
import '../entities/page_data.dart';
import '../entities/partner_application.dart';
import '../entities/review_item.dart';
import '../entities/review_summary.dart';
import '../entities/service_category.dart';
import '../entities/service_item.dart';
import '../entities/story_analytics.dart';
import '../entities/story_item.dart';
import '../repositories/partner_repository.dart';

class PartnerUseCases {
  const PartnerUseCases(this.repository);

  final PartnerRepository repository;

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
  }) {
    return repository.submitApplication(
      bin: bin,
      companyName: companyName,
      city: city,
      phone: phone,
      email: email,
      description: description,
      address: address,
      region: region,
      whatsapp: whatsapp,
      telegram: telegram,
      instagram: instagram,
      website: website,
      logoUrl: logoUrl,
    );
  }

  Future<PartnerApplication?> getMyApplication() =>
      repository.getMyApplication();
}

class PartnerServicesUseCases {
  const PartnerServicesUseCases(this.repository);

  final PartnerServicesRepository repository;

  Future<List<ServiceCategory>> getCategories() => repository.getCategories();

  Future<PageData<ServiceItem>> getMyServices({int page = 0, int size = 20}) {
    return repository.getMyServices(page: page, size: size);
  }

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
  }) {
    return repository.createService(
      categoryId: categoryId,
      name: name,
      shortDescription: shortDescription,
      fullDescription: fullDescription,
      priceFrom: priceFrom,
      priceTo: priceTo,
      priceType: priceType,
      city: city,
      address: address,
      thumbnail: thumbnail,
      imageUrls: imageUrls,
    );
  }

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
  }) {
    return repository.updateService(
      serviceId: serviceId,
      name: name,
      shortDescription: shortDescription,
      fullDescription: fullDescription,
      priceFrom: priceFrom,
      priceTo: priceTo,
      priceType: priceType,
      city: city,
      address: address,
      thumbnail: thumbnail,
      imageUrls: imageUrls,
      isActive: isActive,
    );
  }

  Future<String> deleteService(String serviceId) =>
      repository.deleteService(serviceId);
}

class PartnerBookingsUseCases {
  const PartnerBookingsUseCases(this.repository);

  final PartnerBookingsRepository repository;

  Future<PageData<BookingItem>> getBookings({
    String? status,
    int page = 0,
    int size = 20,
  }) {
    return repository.getBookings(status: status, page: page, size: size);
  }

  Future<BookingItem> getBookingById(String bookingId) =>
      repository.getBookingById(bookingId);

  Future<BookingItem> confirmBooking(String bookingId) =>
      repository.confirmBooking(bookingId);

  Future<BookingItem> rejectBooking(
    String bookingId, {
    String? rejectionReason,
  }) {
    return repository.rejectBooking(
      bookingId,
      rejectionReason: rejectionReason,
    );
  }

  Future<BookingItem> completeBooking(String bookingId) =>
      repository.completeBooking(bookingId);
}

class PartnerReviewsUseCases {
  const PartnerReviewsUseCases(this.repository);

  final PartnerReviewsRepository repository;

  Future<PageData<ReviewItem>> getServiceReviews(
    String serviceId, {
    String sort = 'NEW',
    int page = 0,
    int size = 20,
  }) {
    return repository.getServiceReviews(
      serviceId,
      sort: sort,
      page: page,
      size: size,
    );
  }

  Future<ReviewSummary> getServiceSummary(String serviceId) =>
      repository.getServiceSummary(serviceId);
}

class PartnerStoriesUseCases {
  const PartnerStoriesUseCases(this.repository);

  final PartnerStoriesRepository repository;

  Future<StoryItem> createStory({
    required String serviceId,
    required String mediaUrl,
    required String mediaType,
    String? caption,
    required String paymentMethod,
  }) {
    return repository.createStory(
      serviceId: serviceId,
      mediaUrl: mediaUrl,
      mediaType: mediaType,
      caption: caption,
      paymentMethod: paymentMethod,
    );
  }

  Future<PageData<StoryItem>> getMyStories({int page = 0, int size = 20}) {
    return repository.getMyStories(page: page, size: size);
  }

  Future<StoryAnalytics> getStoryAnalytics(String storyId) =>
      repository.getStoryAnalytics(storyId);

  Future<String> deleteStory(String storyId) => repository.deleteStory(storyId);
}
