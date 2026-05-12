import '../../domain/entities/story_analytics.dart';
import 'mapper_utils.dart';

class StoryAnalyticsMapper {
  static StoryAnalytics fromJson(Map<String, dynamic> json) {
    return StoryAnalytics(
      storyId: readString(json['storyId']),
      viewsCount: readInt(json['viewsCount']),
      status: readString(json['status']),
      createdAt: readDateTime(json['createdAt']),
      expiresAt: readDateTime(json['expiresAt']),
    );
  }
}
