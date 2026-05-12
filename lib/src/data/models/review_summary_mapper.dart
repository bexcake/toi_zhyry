import '../../domain/entities/review_summary.dart';
import 'mapper_utils.dart';

class ReviewSummaryMapper {
  static ReviewSummary fromJson(Map<String, dynamic> json) {
    return ReviewSummary(
      averageRating: readDouble(json['averageRating']),
      totalReviews: readInt(json['totalReviews']),
    );
  }
}
