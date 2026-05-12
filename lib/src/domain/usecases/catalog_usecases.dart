import '../entities/service_category.dart';
import '../entities/service_item.dart';
import '../repositories/catalog_repository.dart';

class CatalogUseCases {
  const CatalogUseCases(this.repository);

  final CatalogRepository repository;

  Future<List<ServiceCategory>> getCategories() => repository.getCategories();

  Future<List<ServiceItem>> getPopularServices({int limit = 6}) =>
      repository.getPopularServices(limit: limit);

  Future<List<ServiceItem>> searchServices({
    String? searchQuery,
    String? categoryId,
    int size = 20,
  }) {
    return repository.searchServices(
      searchQuery: searchQuery,
      categoryId: categoryId,
      size: size,
    );
  }

  Future<ServiceItem> getServiceDetail(String serviceId) =>
      repository.getServiceDetail(serviceId);
}
