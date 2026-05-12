class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.nameRu,
    required this.nameKz,
    required this.slug,
    required this.description,
    required this.icon,
  });

  final String id;
  final String nameRu;
  final String nameKz;
  final String slug;
  final String description;
  final String icon;

  String get displayName => nameRu.isNotEmpty ? nameRu : nameKz;
}
