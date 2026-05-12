import '../../domain/entities/service_category.dart';
import 'mapper_utils.dart';

class CategoryMapper {
  static ServiceCategory fromJson(Map<String, dynamic> json) {
    return ServiceCategory(
      id: readString(json['id']),
      nameRu: readString(json['nameRu']),
      nameKz: readString(json['nameKz']),
      slug: readString(json['slug']),
      description: readString(json['description']),
      icon: readString(json['icon']),
    );
  }
}
