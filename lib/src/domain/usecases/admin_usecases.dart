import '../entities/admin_review_item.dart';
import '../entities/admin_user_item.dart';
import '../entities/app_user_role.dart';
import '../entities/page_data.dart';
import '../entities/partner_application.dart';
import '../entities/service_category.dart';
import '../entities/service_item.dart';
import '../entities/story_item.dart';
import '../entities/subscription_plan.dart';
import '../entities/user_statistics.dart';
import '../repositories/admin_repository.dart';

class AdminUsersUseCases {
  const AdminUsersUseCases(this.repository);

  final AdminUsersRepository repository;

  Future<PageData<AdminUserItem>> getUsers({
    int page = 0,
    int size = 20,
    String? role,
    String? search,
    bool? emailVerified,
  }) {
    return repository.getUsers(
      page: page,
      size: size,
      role: role,
      search: search,
      emailVerified: emailVerified,
    );
  }

  Future<AdminUserItem> createUser({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required String city,
    required AppUserRole role,
    bool emailVerified = false,
  }) {
    return repository.createUser(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      city: city,
      role: role,
      emailVerified: emailVerified,
    );
  }

  Future<AdminUserItem> setUserRole(String userId, AppUserRole role) {
    return repository.setUserRole(userId, role);
  }

  Future<AdminUserItem> setActiveStatus(String userId, bool isActive) {
    return repository.setActiveStatus(userId, isActive);
  }

  Future<UserStatistics> getStatistics() => repository.getStatistics();
}

class AdminPartnersUseCases {
  const AdminPartnersUseCases(this.repository);

  final AdminPartnersRepository repository;

  Future<List<PartnerApplication>> getPendingPartners() =>
      repository.getPendingPartners();

  Future<List<PartnerApplication>> getPartnersByStatus(String status) =>
      repository.getPartnersByStatus(status);

  Future<PartnerApplication> reviewPartnerApplication(
    String partnerId, {
    required bool approved,
    String? rejectionReason,
  }) {
    return repository.reviewPartnerApplication(
      partnerId,
      approved: approved,
      rejectionReason: rejectionReason,
    );
  }
}

class AdminServicesUseCases {
  const AdminServicesUseCases(this.repository);

  final AdminServicesRepository repository;

  Future<PageData<ServiceItem>> getServices({
    int page = 0,
    int size = 20,
    String sortBy = 'createdAt',
    String sortDirection = 'DESC',
  }) {
    return repository.getServices(
      page: page,
      size: size,
      sortBy: sortBy,
      sortDirection: sortDirection,
    );
  }

  Future<List<ServiceItem>> getPendingServices() =>
      repository.getPendingServices();

  Future<ServiceItem> setActiveStatus(String serviceId, bool isActive) =>
      repository.setActiveStatus(serviceId, isActive);

  Future<ServiceItem> setApprovalStatus(
    String serviceId, {
    required bool isApproved,
    String? rejectionReason,
  }) {
    return repository.setApprovalStatus(
      serviceId,
      isApproved: isApproved,
      rejectionReason: rejectionReason,
    );
  }
}

class AdminCategoriesUseCases {
  const AdminCategoriesUseCases(this.repository);

  final AdminCategoriesRepository repository;

  Future<List<ServiceCategory>> getCategories() => repository.getCategories();

  Future<ServiceCategory> createCategory({
    required String nameRu,
    required String nameKz,
    required String slug,
    String? description,
    String? icon,
    int? displayOrder,
  }) {
    return repository.createCategory(
      nameRu: nameRu,
      nameKz: nameKz,
      slug: slug,
      description: description,
      icon: icon,
      displayOrder: displayOrder,
    );
  }

  Future<ServiceCategory> updateCategory({
    required String categoryId,
    required String nameRu,
    required String nameKz,
    required String slug,
    String? description,
    String? icon,
    int? displayOrder,
  }) {
    return repository.updateCategory(
      categoryId: categoryId,
      nameRu: nameRu,
      nameKz: nameKz,
      slug: slug,
      description: description,
      icon: icon,
      displayOrder: displayOrder,
    );
  }

  Future<String> deleteCategory(String categoryId) =>
      repository.deleteCategory(categoryId);
}

class AdminSubscriptionPlansUseCases {
  const AdminSubscriptionPlansUseCases(this.repository);

  final AdminSubscriptionPlansRepository repository;

  Future<List<SubscriptionPlan>> listPlans() => repository.listPlans();

  Future<SubscriptionPlan> createPlan({
    required String name,
    required String slug,
    required String description,
    required double price,
    required int durationDays,
    required bool isFree,
    required int displayOrder,
  }) {
    return repository.createPlan(
      name: name,
      slug: slug,
      description: description,
      price: price,
      durationDays: durationDays,
      isFree: isFree,
      displayOrder: displayOrder,
    );
  }

  Future<SubscriptionPlan> updatePlan({
    required String planId,
    required String name,
    required String description,
    required double price,
    required int durationDays,
    required bool isFree,
    required int displayOrder,
  }) {
    return repository.updatePlan(
      planId: planId,
      name: name,
      description: description,
      price: price,
      durationDays: durationDays,
      isFree: isFree,
      displayOrder: displayOrder,
    );
  }

  Future<String> activatePlan(String planId) => repository.activatePlan(planId);

  Future<String> deactivatePlan(String planId) =>
      repository.deactivatePlan(planId);
}

class AdminReviewsUseCases {
  const AdminReviewsUseCases(this.repository);

  final AdminReviewsRepository repository;

  Future<PageData<AdminReviewItem>> getReviews({int page = 0, int size = 20}) {
    return repository.getReviews(page: page, size: size);
  }

  Future<String> hideReview(String reviewId) => repository.hideReview(reviewId);

  Future<String> showReview(String reviewId) => repository.showReview(reviewId);

  Future<String> deleteReview(String reviewId) =>
      repository.deleteReview(reviewId);
}

class AdminStoriesUseCases {
  const AdminStoriesUseCases(this.repository);

  final AdminStoriesRepository repository;

  Future<PageData<StoryItem>> getStories({
    String? status,
    int page = 0,
    int size = 20,
  }) {
    return repository.getStories(status: status, page: page, size: size);
  }

  Future<String> removeStory(String storyId) => repository.removeStory(storyId);
}
