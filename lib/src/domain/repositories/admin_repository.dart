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

abstract class AdminUsersRepository {
  Future<PageData<AdminUserItem>> getUsers({
    int page = 0,
    int size = 20,
    String? role,
    String? search,
    bool? emailVerified,
  });

  Future<AdminUserItem> createUser({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required String city,
    required AppUserRole role,
    bool emailVerified = false,
  });

  Future<AdminUserItem> setUserRole(String userId, AppUserRole role);

  Future<AdminUserItem> setActiveStatus(String userId, bool isActive);

  Future<UserStatistics> getStatistics();
}

abstract class AdminPartnersRepository {
  Future<List<PartnerApplication>> getPendingPartners();

  Future<List<PartnerApplication>> getPartnersByStatus(String status);

  Future<PartnerApplication> reviewPartnerApplication(
    String partnerId, {
    required bool approved,
    String? rejectionReason,
  });
}

abstract class AdminServicesRepository {
  Future<PageData<ServiceItem>> getServices({
    int page = 0,
    int size = 20,
    String sortBy = 'createdAt',
    String sortDirection = 'DESC',
  });

  Future<List<ServiceItem>> getPendingServices();

  Future<ServiceItem> setActiveStatus(String serviceId, bool isActive);

  Future<ServiceItem> setApprovalStatus(
    String serviceId, {
    required bool isApproved,
    String? rejectionReason,
  });
}

abstract class AdminCategoriesRepository {
  Future<List<ServiceCategory>> getCategories();

  Future<ServiceCategory> createCategory({
    required String nameRu,
    required String nameKz,
    required String slug,
    String? description,
    String? icon,
    int? displayOrder,
  });

  Future<ServiceCategory> updateCategory({
    required String categoryId,
    required String nameRu,
    required String nameKz,
    required String slug,
    String? description,
    String? icon,
    int? displayOrder,
  });

  Future<String> deleteCategory(String categoryId);
}

abstract class AdminSubscriptionPlansRepository {
  Future<List<SubscriptionPlan>> listPlans();

  Future<SubscriptionPlan> createPlan({
    required String name,
    required String slug,
    required String description,
    required double price,
    required int durationDays,
    required bool isFree,
    required int displayOrder,
  });

  Future<SubscriptionPlan> updatePlan({
    required String planId,
    required String name,
    required String description,
    required double price,
    required int durationDays,
    required bool isFree,
    required int displayOrder,
  });

  Future<String> activatePlan(String planId);

  Future<String> deactivatePlan(String planId);
}

abstract class AdminReviewsRepository {
  Future<PageData<AdminReviewItem>> getReviews({int page = 0, int size = 20});

  Future<String> hideReview(String reviewId);

  Future<String> showReview(String reviewId);

  Future<String> deleteReview(String reviewId);
}

abstract class AdminStoriesRepository {
  Future<PageData<StoryItem>> getStories({
    String? status,
    int page = 0,
    int size = 20,
  });

  Future<String> removeStory(String storyId);
}
