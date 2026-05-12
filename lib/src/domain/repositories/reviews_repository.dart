import '../entities/review_item.dart';
import '../entities/review_summary.dart';

abstract class ReviewsRepository {
  Future<List<ReviewItem>> getServiceReviews(String serviceId, {int size = 10});

  Future<ReviewSummary> getServiceSummary(String serviceId);
}
