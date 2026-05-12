import '../entities/review_item.dart';
import '../entities/review_summary.dart';
import '../repositories/reviews_repository.dart';

class ReviewsUseCases {
  const ReviewsUseCases(this.repository);

  final ReviewsRepository repository;

  Future<List<ReviewItem>> getServiceReviews(
    String serviceId, {
    int size = 10,
  }) {
    return repository.getServiceReviews(serviceId, size: size);
  }

  Future<ReviewSummary> getServiceSummary(String serviceId) =>
      repository.getServiceSummary(serviceId);
}
