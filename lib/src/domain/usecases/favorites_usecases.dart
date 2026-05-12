import '../entities/service_item.dart';
import '../repositories/favorites_repository.dart';

class FavoritesUseCases {
  const FavoritesUseCases(this.repository);

  final FavoritesRepository repository;

  Future<List<ServiceItem>> getFavorites() => repository.getFavorites();

  Future<void> add(String serviceId) => repository.add(serviceId);

  Future<void> remove(String serviceId) => repository.remove(serviceId);
}
