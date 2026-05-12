import '../../core/network/api_client.dart';
import '../../domain/entities/service_item.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../models/service_mapper.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  const FavoritesRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<void> add(String serviceId) async {
    await _client.postJson(
      '/api/v1/favorites/$serviceId',
      authMode: AuthMode.required,
    );
  }

  @override
  Future<List<ServiceItem>> getFavorites() async {
    final data =
        await _client.getJson(
              '/api/v1/favorites',
              query: const {'page': '0', 'size': '50'},
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return ServiceMapper.fromList(data['content']);
  }

  @override
  Future<void> remove(String serviceId) async {
    await _client.deleteJson(
      '/api/v1/favorites/$serviceId',
      authMode: AuthMode.required,
    );
  }
}
