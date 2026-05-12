import '../../domain/entities/page_data.dart';
import 'mapper_utils.dart';

class PageMapper {
  static PageData<T> fromJson<T>(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> item) itemFactory,
  ) {
    final content = (json['content'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => itemFactory(Map<String, dynamic>.from(item)))
        .toList();
    return PageData<T>(
      items: content,
      totalElements: readInt(json['totalElements']),
      totalPages: readInt(json['totalPages']),
      page: readInt(json['number'] ?? json['page']),
      size: readInt(json['size']),
    );
  }
}
