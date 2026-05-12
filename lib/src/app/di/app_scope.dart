import 'package:flutter/foundation.dart';

import '../../core/network/api_client.dart';
import '../../core/storage/token_storage.dart';
import '../../data/repositories/app_repositories_impl.dart';
import '../../domain/entities/app_entities.dart';
import '../../domain/usecases/app_usecases.dart';

class SessionController extends ChangeNotifier {
  SessionController({
    required this.client,
    required this.authUseCases,
    required this.profileUseCases,
  }) {
    client.onTokensChanged = () {
      _tokens = client.tokens;
      notifyListeners();
    };
  }

  final ApiClient client;
  final AuthUseCases authUseCases;
  final ProfileUseCases profileUseCases;

  AuthTokens? _tokens;
  UserProfile? _profile;
  bool _initialized = false;

  AuthTokens? get tokens => _tokens;
  UserProfile? get profile => _profile;
  bool get initialized => _initialized;
  bool get isAuthenticated => _tokens != null;

  Future<void> initialize() async {
    await client.loadStoredTokens();
    _tokens = client.tokens;
    if (_tokens != null) {
      try {
        _profile = await profileUseCases.getMyProfile();
      } catch (_) {
        await client.updateTokens(null);
        _tokens = null;
        _profile = null;
      }
    }
    _initialized = true;
    notifyListeners();
  }

  Future<String> register({
    required String firstName,
    required String lastName,
    required String city,
    required String phone,
    required String email,
    required String password,
  }) {
    return authUseCases.register(
      firstName: firstName,
      lastName: lastName,
      city: city,
      phone: phone,
      email: email,
      password: password,
    );
  }

  Future<void> login({required String email, required String password}) async {
    _tokens = await authUseCases.login(email: email, password: password);
    _profile = await profileUseCases.getMyProfile();
    notifyListeners();
  }

  Future<void> logout() async {
    await authUseCases.logout();
    _tokens = null;
    _profile = null;
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    _profile = await profileUseCases.getMyProfile();
    notifyListeners();
  }

  Future<void> updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
    required String city,
  }) async {
    _profile = await profileUseCases.updateProfile(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      city: city,
    );
    notifyListeners();
  }
}

class AppScope {
  AppScope._({
    required this.session,
    required this.catalogUseCases,
    required this.reviewsUseCases,
    required this.favoritesUseCases,
    required this.bookingsUseCases,
    required this.profileUseCases,
    required this.cartUseCases,
    required this.notificationsUseCases,
    required this.chatsUseCases,
    required this.adminPartnersUseCases,
    required this.adminServicesUseCases,
    required this.adminCategoriesUseCases,
    required this.partnerUseCases,
    required this.partnerServicesUseCases,
    required this.partnerBookingsUseCases,
    required this.partnerReviewsUseCases,
    required this.partnerStoriesUseCases,
    required this.subscriptionUseCases,
    required this.paymentUseCases,
    required this.adminUsersUseCases,
    required this.adminSubscriptionPlansUseCases,
    required this.adminReviewsUseCases,
    required this.adminStoriesUseCases,
  });

  factory AppScope.create() {
    final client = ApiClient(storage: TokenStorage());

    final authRepository = AuthRepositoryImpl(client);
    final catalogRepository = CatalogRepositoryImpl(client);
    final reviewsRepository = ReviewsRepositoryImpl(client);
    final favoritesRepository = FavoritesRepositoryImpl(client);
    final bookingsRepository = BookingsRepositoryImpl(client);
    final profileRepository = ProfileRepositoryImpl(client);
    final cartRepository = CartRepositoryImpl(client);
    final notificationsRepository = NotificationsRepositoryImpl(client);
    final chatsRepository = ChatsRepositoryImpl(client);
    final adminPartnersRepository = AdminPartnersRepositoryImpl(client);
    final adminServicesRepository = AdminServicesRepositoryImpl(client);
    final adminCategoriesRepository = AdminCategoriesRepositoryImpl(client);
    final partnerRepository = PartnerRepositoryImpl(client);
    final partnerServicesRepository = PartnerServicesRepositoryImpl(client);
    final partnerBookingsRepository = PartnerBookingsRepositoryImpl(client);
    final partnerReviewsRepository = PartnerReviewsRepositoryImpl(client);
    final partnerStoriesRepository = PartnerStoriesRepositoryImpl(client);
    final subscriptionRepository = SubscriptionRepositoryImpl(client);
    final paymentRepository = PaymentRepositoryImpl(client);
    final adminUsersRepository = AdminUsersRepositoryImpl(client);
    final adminSubscriptionPlansRepository =
        AdminSubscriptionPlansRepositoryImpl(client);
    final adminReviewsRepository = AdminReviewsRepositoryImpl(client);
    final adminStoriesRepository = AdminStoriesRepositoryImpl(client);

    final authUseCases = AuthUseCases(authRepository);
    final catalogUseCases = CatalogUseCases(catalogRepository);
    final reviewsUseCases = ReviewsUseCases(reviewsRepository);
    final favoritesUseCases = FavoritesUseCases(favoritesRepository);
    final bookingsUseCases = BookingsUseCases(bookingsRepository);
    final profileUseCases = ProfileUseCases(profileRepository);
    final cartUseCases = CartUseCases(cartRepository);
    final notificationsUseCases = NotificationsUseCases(
      notificationsRepository,
    );
    final chatsUseCases = ChatsUseCases(chatsRepository);
    final adminPartnersUseCases = AdminPartnersUseCases(
      adminPartnersRepository,
    );
    final adminServicesUseCases = AdminServicesUseCases(
      adminServicesRepository,
    );
    final adminCategoriesUseCases = AdminCategoriesUseCases(
      adminCategoriesRepository,
    );
    final partnerUseCases = PartnerUseCases(partnerRepository);
    final partnerServicesUseCases = PartnerServicesUseCases(
      partnerServicesRepository,
    );
    final partnerBookingsUseCases = PartnerBookingsUseCases(
      partnerBookingsRepository,
    );
    final partnerReviewsUseCases = PartnerReviewsUseCases(
      partnerReviewsRepository,
    );
    final partnerStoriesUseCases = PartnerStoriesUseCases(
      partnerStoriesRepository,
    );
    final subscriptionUseCases = SubscriptionUseCases(subscriptionRepository);
    final paymentUseCases = PaymentUseCases(paymentRepository);
    final adminUsersUseCases = AdminUsersUseCases(adminUsersRepository);
    final adminSubscriptionPlansUseCases = AdminSubscriptionPlansUseCases(
      adminSubscriptionPlansRepository,
    );
    final adminReviewsUseCases = AdminReviewsUseCases(adminReviewsRepository);
    final adminStoriesUseCases = AdminStoriesUseCases(adminStoriesRepository);

    final session = SessionController(
      client: client,
      authUseCases: authUseCases,
      profileUseCases: profileUseCases,
    );

    return AppScope._(
      session: session,
      catalogUseCases: catalogUseCases,
      reviewsUseCases: reviewsUseCases,
      favoritesUseCases: favoritesUseCases,
      bookingsUseCases: bookingsUseCases,
      profileUseCases: profileUseCases,
      cartUseCases: cartUseCases,
      notificationsUseCases: notificationsUseCases,
      chatsUseCases: chatsUseCases,
      adminPartnersUseCases: adminPartnersUseCases,
      adminServicesUseCases: adminServicesUseCases,
      adminCategoriesUseCases: adminCategoriesUseCases,
      partnerUseCases: partnerUseCases,
      partnerServicesUseCases: partnerServicesUseCases,
      partnerBookingsUseCases: partnerBookingsUseCases,
      partnerReviewsUseCases: partnerReviewsUseCases,
      partnerStoriesUseCases: partnerStoriesUseCases,
      subscriptionUseCases: subscriptionUseCases,
      paymentUseCases: paymentUseCases,
      adminUsersUseCases: adminUsersUseCases,
      adminSubscriptionPlansUseCases: adminSubscriptionPlansUseCases,
      adminReviewsUseCases: adminReviewsUseCases,
      adminStoriesUseCases: adminStoriesUseCases,
    );
  }

  final SessionController session;
  final CatalogUseCases catalogUseCases;
  final ReviewsUseCases reviewsUseCases;
  final FavoritesUseCases favoritesUseCases;
  final BookingsUseCases bookingsUseCases;
  final ProfileUseCases profileUseCases;
  final CartUseCases cartUseCases;
  final NotificationsUseCases notificationsUseCases;
  final ChatsUseCases chatsUseCases;
  final AdminPartnersUseCases adminPartnersUseCases;
  final AdminServicesUseCases adminServicesUseCases;
  final AdminCategoriesUseCases adminCategoriesUseCases;
  final PartnerUseCases partnerUseCases;
  final PartnerServicesUseCases partnerServicesUseCases;
  final PartnerBookingsUseCases partnerBookingsUseCases;
  final PartnerReviewsUseCases partnerReviewsUseCases;
  final PartnerStoriesUseCases partnerStoriesUseCases;
  final SubscriptionUseCases subscriptionUseCases;
  final PaymentUseCases paymentUseCases;
  final AdminUsersUseCases adminUsersUseCases;
  final AdminSubscriptionPlansUseCases adminSubscriptionPlansUseCases;
  final AdminReviewsUseCases adminReviewsUseCases;
  final AdminStoriesUseCases adminStoriesUseCases;
}
