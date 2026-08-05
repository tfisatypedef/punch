import '../json_util.dart';

/// A normalized category (from `kick.com/api/v1/categories/top` and
/// `kick.com/api/v1/categories`).
class CategoryDto {
  final int id;
  final String name;
  final String slug;
  final int viewers;
  final String? bannerUrl;
  final String? icon;

  const CategoryDto({
    required this.id,
    required this.name,
    required this.slug,
    this.viewers = 0,
    this.bannerUrl,
    this.icon,
  });

  factory CategoryDto.fromTopJson(Map<String, dynamic> json) {
    final banner = json['banner'] as Map<String, dynamic>? ?? const {};
    return CategoryDto(
      id: toIntOrNull(json['id']) ?? 0,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      viewers: toIntOrNull(json['viewers']) ?? 0,
      bannerUrl: banner['src'] as String?,
      icon: null,
    );
  }

  factory CategoryDto.fromFlatJson(Map<String, dynamic> json) {
    return CategoryDto(
      id: toIntOrNull(json['id']) ?? 0,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      viewers: 0,
      bannerUrl: null,
      icon: json['icon'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        'viewers': viewers,
        'banner_url': bannerUrl,
        'icon': icon,
      };

  factory CategoryDto.fromJson(Map<String, dynamic> json) {
    return CategoryDto(
      id: toIntOrNull(json['id']) ?? 0,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      viewers: toIntOrNull(json['viewers']) ?? 0,
      bannerUrl: json['banner_url'] as String?,
      icon: json['icon'] as String?,
    );
  }
}
