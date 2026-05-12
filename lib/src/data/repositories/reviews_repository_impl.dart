import '../../core/network/api_client.dart';
import '../../domain/entities/review_item.dart';
import '../../domain/entities/review_summary.dart';
import '../../domain/repositories/reviews_repository.dart';
import '../models/review_mapper.dart';
import '../models/review_summary_mapper.dart';

class ReviewsRepositoryImpl implements ReviewsRepository {
  const ReviewsRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<ReviewItem>> getServiceReviews(
    String serviceId, {
    int size = 10,
  }) async {
    final data =
        await _client.getJson(
              '/api/v1/reviews/service/$serviceId',
              query: {'page': '0', 'size': '$size', 'sort': 'NEW'},
              authMode: AuthMode.optional,
            )
            as Map<String, dynamic>;
    return ReviewMapper.fromList(data['content']);
  }

  @override
  Future<ReviewSummary> getServiceSummary(String serviceId) async {
    final data =
        await _client.getJson(
              '/api/v1/reviews/service/$serviceId/summary',
              authMode: AuthMode.optional,
            )
            as Map<String, dynamic>;
    return ReviewSummaryMapper.fromJson(data);
  }
}
