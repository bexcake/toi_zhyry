import '../entities/service_item.dart';

abstract class FavoritesRepository {
  Future<List<ServiceItem>> getFavorites();

  Future<void> add(String serviceId);

  Future<void> remove(String serviceId);
}
