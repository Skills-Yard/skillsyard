class RemoteCategory {
  const RemoteCategory({
    required this.id,
    required this.slug,
    required this.title,
    required this.icon,
    required this.index,
  });

  factory RemoteCategory.fromJson(Map<String, dynamic> json) {
    return RemoteCategory(
      id: json['_id'] as String,
      slug: json['slug'] as String,
      title: json['title'] as String,
      icon: json['icon'] as String? ?? '',
      index: json['index'] as int? ?? 0,
    );
  }

  final String id;
  final String slug;
  final String title;
  final String icon;
  final int index;
}
