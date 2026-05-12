import '../../core/network/api_client.dart';
import '../../domain/entities/admin_review_item.dart';
import '../../domain/entities/admin_user_item.dart';
import '../../domain/entities/app_user_role.dart';
import '../../domain/entities/page_data.dart';
import '../../domain/entities/partner_application.dart';
import '../../domain/entities/service_category.dart';
import '../../domain/entities/service_item.dart';
import '../../domain/entities/story_item.dart';
import '../../domain/entities/subscription_plan.dart';
import '../../domain/entities/user_statistics.dart';
import '../../domain/repositories/admin_repository.dart';
import '../models/admin_review_mapper.dart';
import '../models/admin_user_mapper.dart';
import '../models/category_mapper.dart';
import '../models/page_mapper.dart';
import '../models/partner_application_mapper.dart';
import '../models/service_mapper.dart';
import '../models/story_mapper.dart';
import '../models/subscription_plan_mapper.dart';

class AdminUsersRepositoryImpl implements AdminUsersRepository {
  const AdminUsersRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<AdminUserItem> createUser({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required String city,
    required AppUserRole role,
    bool emailVerified = false,
  }) async {
    final data =
        await _client.postJson(
              '/api/v1/admin/users',
              authMode: AuthMode.required,
              body: {
                'email': email.trim(),
                'password': password,
                'firstName': firstName.trim(),
                'lastName': lastName.trim(),
                'phone': phone.trim(),
                'city': city.trim(),
                'role': role.apiValue,
                'emailVerified': emailVerified,
              },
            )
            as Map<String, dynamic>;
    return AdminUserMapper.fromJson(data);
  }

  @override
  Future<PageData<AdminUserItem>> getUsers({
    int page = 0,
    int size = 20,
    String? role,
    String? search,
    bool? emailVerified,
  }) async {
    final data =
        await _client.getJson(
              '/api/v1/admin/users',
              query: {
                'page': '$page',
                'size': '$size',
                'role': role,
                'search': search?.trim(),
                if (emailVerified != null) 'emailVerified': '$emailVerified',
              },
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return PageMapper.fromJson<AdminUserItem>(data, AdminUserMapper.fromJson);
  }

  @override
  Future<UserStatistics> getStatistics() async {
    final data =
        await _client.getJson(
              '/api/v1/admin/users/statistics',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return UserStatisticsMapper.fromJson(data);
  }

  @override
  Future<AdminUserItem> setActiveStatus(String userId, bool isActive) async {
    final data =
        await _client.patchJson(
              '/api/v1/admin/users/$userId/active-status',
              authMode: AuthMode.required,
              body: {'isActive': isActive},
            )
            as Map<String, dynamic>;
    return AdminUserMapper.fromJson(data);
  }

  @override
  Future<AdminUserItem> setUserRole(String userId, AppUserRole role) async {
    final data =
        await _client.patchJson(
              '/api/v1/admin/users/$userId/role',
              authMode: AuthMode.required,
              body: {'role': role.apiValue},
            )
            as Map<String, dynamic>;
    return AdminUserMapper.fromJson(data);
  }
}

class AdminPartnersRepositoryImpl implements AdminPartnersRepository {
  const AdminPartnersRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<PartnerApplication>> getPartnersByStatus(String status) async {
    final data =
        await _client.getJson(
              '/api/v1/admin/partners/status/$status',
              authMode: AuthMode.required,
            )
            as List<dynamic>;
    return data
        .whereType<Map>()
        .map(
          (item) => PartnerApplicationMapper.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  @override
  Future<List<PartnerApplication>> getPendingPartners() async {
    final data =
        await _client.getJson(
              '/api/v1/admin/partners/pending',
              authMode: AuthMode.required,
            )
            as List<dynamic>;
    return data
        .whereType<Map>()
        .map(
          (item) => PartnerApplicationMapper.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  @override
  Future<PartnerApplication> reviewPartnerApplication(
    String partnerId, {
    required bool approved,
    String? rejectionReason,
  }) async {
    final data =
        await _client.postJson(
              '/api/v1/admin/partners/$partnerId/approve',
              authMode: AuthMode.required,
              body: {
                'approved': approved,
                if (rejectionReason?.trim().isNotEmpty == true)
                  'rejectionReason': rejectionReason!.trim(),
              },
            )
            as Map<String, dynamic>;
    return PartnerApplicationMapper.fromJson(data);
  }
}

class AdminServicesRepositoryImpl implements AdminServicesRepository {
  const AdminServicesRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<ServiceItem>> getPendingServices() async {
    final data =
        await _client.getJson(
              '/api/v1/admin/services/pending',
              authMode: AuthMode.required,
            )
            as List<dynamic>;
    return ServiceMapper.fromList(data);
  }

  @override
  Future<PageData<ServiceItem>> getServices({
    int page = 0,
    int size = 20,
    String sortBy = 'createdAt',
    String sortDirection = 'DESC',
  }) async {
    final data =
        await _client.getJson(
              '/api/v1/admin/services',
              query: {
                'page': '$page',
                'size': '$size',
                'sortBy': sortBy,
                'sortDirection': sortDirection,
              },
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return PageMapper.fromJson<ServiceItem>(data, ServiceMapper.fromJson);
  }

  @override
  Future<ServiceItem> setActiveStatus(String serviceId, bool isActive) async {
    final data =
        await _client.patchJson(
              '/api/v1/admin/services/$serviceId/active-status',
              authMode: AuthMode.required,
              body: {'isActive': isActive},
            )
            as Map<String, dynamic>;
    return ServiceMapper.fromJson(data);
  }

  @override
  Future<ServiceItem> setApprovalStatus(
    String serviceId, {
    required bool isApproved,
    String? rejectionReason,
  }) async {
    final data =
        await _client.patchJson(
              '/api/v1/admin/services/$serviceId/approval-status',
              authMode: AuthMode.required,
              body: {
                'isApproved': isApproved,
                if (rejectionReason?.trim().isNotEmpty == true)
                  'rejectionReason': rejectionReason!.trim(),
              },
            )
            as Map<String, dynamic>;
    return ServiceMapper.fromJson(data);
  }
}

class AdminCategoriesRepositoryImpl implements AdminCategoriesRepository {
  const AdminCategoriesRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<ServiceCategory> createCategory({
    required String nameRu,
    required String nameKz,
    required String slug,
    String? description,
    String? icon,
    int? displayOrder,
  }) async {
    final data =
        await _client.postJson(
              '/api/v1/admin/categories',
              authMode: AuthMode.required,
              body: {
                'nameRu': nameRu.trim(),
                'nameKz': nameKz.trim(),
                'slug': slug.trim(),
                if (description?.trim().isNotEmpty == true)
                  'description': description!.trim(),
                if (icon?.trim().isNotEmpty == true) 'icon': icon!.trim(),
                if (displayOrder != null) 'displayOrder': displayOrder,
              },
            )
            as Map<String, dynamic>;
    return CategoryMapper.fromJson(data);
  }

  @override
  Future<String> deleteCategory(String categoryId) async {
    final data =
        await _client.deleteJson(
              '/api/v1/admin/categories/$categoryId',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return data['message']?.toString() ?? 'Категория удалена';
  }

  @override
  Future<List<ServiceCategory>> getCategories() async {
    final data =
        await _client.getJson(
              '/api/v1/admin/categories',
              authMode: AuthMode.required,
            )
            as List<dynamic>;
    return data
        .whereType<Map>()
        .map((item) => CategoryMapper.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  @override
  Future<ServiceCategory> updateCategory({
    required String categoryId,
    required String nameRu,
    required String nameKz,
    required String slug,
    String? description,
    String? icon,
    int? displayOrder,
  }) async {
    final data =
        await _client.putJson(
              '/api/v1/admin/categories/$categoryId',
              authMode: AuthMode.required,
              body: {
                'nameRu': nameRu.trim(),
                'nameKz': nameKz.trim(),
                'slug': slug.trim(),
                if (description?.trim().isNotEmpty == true)
                  'description': description!.trim(),
                if (icon?.trim().isNotEmpty == true) 'icon': icon!.trim(),
                if (displayOrder != null) 'displayOrder': displayOrder,
              },
            )
            as Map<String, dynamic>;
    return CategoryMapper.fromJson(data);
  }
}

class AdminSubscriptionPlansRepositoryImpl
    implements AdminSubscriptionPlansRepository {
  const AdminSubscriptionPlansRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<String> activatePlan(String planId) async {
    final data =
        await _client.patchJson(
              '/api/v1/admin/subscription-plans/$planId/activate',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return data['message']?.toString() ?? 'Тариф активирован';
  }

  @override
  Future<SubscriptionPlan> createPlan({
    required String name,
    required String slug,
    required String description,
    required double price,
    required int durationDays,
    required bool isFree,
    required int displayOrder,
  }) async {
    final data =
        await _client.postJson(
              '/api/v1/admin/subscription-plans',
              authMode: AuthMode.required,
              body: {
                'name': name.trim(),
                'slug': slug.trim(),
                'description': description.trim(),
                'price': price,
                'durationDays': durationDays,
                'isFree': isFree,
                'displayOrder': displayOrder,
              },
            )
            as Map<String, dynamic>;
    return SubscriptionPlanMapper.fromJson(data);
  }

  @override
  Future<String> deactivatePlan(String planId) async {
    final data =
        await _client.patchJson(
              '/api/v1/admin/subscription-plans/$planId/deactivate',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return data['message']?.toString() ?? 'Тариф деактивирован';
  }

  @override
  Future<List<SubscriptionPlan>> listPlans() async {
    final data =
        await _client.getJson(
              '/api/v1/admin/subscription-plans',
              authMode: AuthMode.required,
            )
            as List<dynamic>;
    return data
        .whereType<Map>()
        .map(
          (item) =>
              SubscriptionPlanMapper.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  @override
  Future<SubscriptionPlan> updatePlan({
    required String planId,
    required String name,
    required String description,
    required double price,
    required int durationDays,
    required bool isFree,
    required int displayOrder,
  }) async {
    final data =
        await _client.putJson(
              '/api/v1/admin/subscription-plans/$planId',
              authMode: AuthMode.required,
              body: {
                'name': name.trim(),
                'description': description.trim(),
                'price': price,
                'durationDays': durationDays,
                'isFree': isFree,
                'displayOrder': displayOrder,
              },
            )
            as Map<String, dynamic>;
    return SubscriptionPlanMapper.fromJson(data);
  }
}

class AdminReviewsRepositoryImpl implements AdminReviewsRepository {
  const AdminReviewsRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<String> deleteReview(String reviewId) async {
    final data =
        await _client.deleteJson(
              '/api/v1/admin/reviews/$reviewId',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return data['message']?.toString() ?? 'Отзыв удален';
  }

  @override
  Future<PageData<AdminReviewItem>> getReviews({
    int page = 0,
    int size = 20,
  }) async {
    final data =
        await _client.getJson(
              '/api/v1/admin/reviews',
              query: {'page': '$page', 'size': '$size'},
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return PageMapper.fromJson<AdminReviewItem>(
      data,
      AdminReviewMapper.fromJson,
    );
  }

  @override
  Future<String> hideReview(String reviewId) async {
    final data =
        await _client.patchJson(
              '/api/v1/admin/reviews/$reviewId/hide',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return data['message']?.toString() ?? 'Отзыв скрыт';
  }

  @override
  Future<String> showReview(String reviewId) async {
    final data =
        await _client.patchJson(
              '/api/v1/admin/reviews/$reviewId/show',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return data['message']?.toString() ?? 'Отзыв восстановлен';
  }
}

class AdminStoriesRepositoryImpl implements AdminStoriesRepository {
  const AdminStoriesRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<PageData<StoryItem>> getStories({
    String? status,
    int page = 0,
    int size = 20,
  }) async {
    final data =
        await _client.getJson(
              '/api/v1/admin/stories',
              query: {'page': '$page', 'size': '$size', 'status': status},
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return PageMapper.fromJson<StoryItem>(data, StoryMapper.fromJson);
  }

  @override
  Future<String> removeStory(String storyId) async {
    final data =
        await _client.deleteJson(
              '/api/v1/admin/stories/$storyId',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return data['message']?.toString() ?? 'Сторис снята';
  }
}
