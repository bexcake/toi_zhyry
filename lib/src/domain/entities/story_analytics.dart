class StoryAnalytics {
  const StoryAnalytics({
    required this.storyId,
    required this.viewsCount,
    required this.status,
    required this.createdAt,
    required this.expiresAt,
  });

  final String storyId;
  final int viewsCount;
  final String status;
  final DateTime? createdAt;
  final DateTime? expiresAt;
}
