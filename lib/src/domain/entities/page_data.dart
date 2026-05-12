class PageData<T> {
  const PageData({
    required this.items,
    required this.totalElements,
    required this.totalPages,
    required this.page,
    required this.size,
  });

  final List<T> items;
  final int totalElements;
  final int totalPages;
  final int page;
  final int size;
}
