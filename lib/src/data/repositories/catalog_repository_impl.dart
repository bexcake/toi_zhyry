import '../../core/network/api_client.dart';
import '../../domain/entities/service_category.dart';
import '../../domain/entities/service_item.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../models/category_mapper.dart';
import '../models/service_mapper.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<ServiceCategory>> getCategories() async {
    final data =
        await _client.getJson('/api/v1/services/categories') as List<dynamic>;
    return data
        .whereType<Map>()
        .map((item) => CategoryMapper.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  @override
  Future<ServiceItem> getServiceDetail(String serviceId) async {
    final data =
        await _client.getJson(
              '/api/v1/services/$serviceId',
              authMode: AuthMode.optional,
            )
            as Map<String, dynamic>;
    return ServiceMapper.fromJson(data);
  }

  @override
  Future<List<ServiceItem>> getPopularServices({int limit = 6}) async {
    final data =
        await _client.getJson(
              '/api/v1/services',
              query: {'page': '0', 'size': '$limit'},
              authMode: AuthMode.optional,
            )
            as Map<String, dynamic>;
    return ServiceMapper.fromList(data['content']);
  }

  @override
  Future<List<ServiceItem>> searchServices({
    String? searchQuery,
    String? categoryId,
    int size = 20,
  }) async {
    final data =
        await _client.getJson(
              '/api/v1/services/filter',
              query: {
                'page': '0',
                'size': '$size',
                'searchQuery': searchQuery?.trim(),
                'categoryId': categoryId,
              },
              authMode: AuthMode.optional,
            )
            as Map<String, dynamic>;
    return ServiceMapper.fromList(data['content']);
  }
}
