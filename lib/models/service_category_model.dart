class ServiceCategoryModel {
  final int id;
  final String name;
  final String? image;
  final String? bannerImage;
  final String imageUrl;
  final String? bannerImageUrl;
  final bool isActive;
  final bool featured;
  final int priority;
  final String? createdAt;
  final String? updatedAt;

  ServiceCategoryModel({
    required this.id,
    required this.name,
    required this.image,
    this.bannerImage,
    required this.imageUrl,
    this.bannerImageUrl,
    required this.isActive,
    required this.featured,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ServiceCategoryModel.fromJson(Map<String, dynamic> json) {
    return ServiceCategoryModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      image: json['image'], // Already nullable in model definition
      bannerImage: json['banner_image'], // Already nullable in model definition
      imageUrl: json['image_url'] ?? '', // Provide empty string default for null
      bannerImageUrl: json['banner_image_url'], // Already nullable in model definition
      isActive: json['is_active'] ?? false,
      featured: json['featured'] ?? false,
      priority: json['priority'] ?? 0,
      createdAt: json['created_at'], // Already nullable in model definition
      updatedAt: json['updated_at'], // Already nullable in model definition
    );
  }
}

class ServiceCategoryResponse {
  final bool success;
  final List<ServiceCategoryModel> data;

  ServiceCategoryResponse({
    required this.success,
    required this.data,
  });

  factory ServiceCategoryResponse.fromJson(Map<String, dynamic> json) {
    // Check if data is a list or an object with a 'data' field
    if (json['data'] is List) {
      // Direct list format
      return ServiceCategoryResponse(
        success: json['success'] ?? true,
        data: (json['data'] as List)
            .map((item) => ServiceCategoryModel.fromJson(item))
            .toList(),
      );
    } else if (json['data'] is Map && (json['data'] as Map).containsKey('data')) {
      // Nested data format with pagination
      return ServiceCategoryResponse(
        success: json['success'] ?? true,
        data: ((json['data'] as Map)['data'] as List)
            .map((item) => ServiceCategoryModel.fromJson(item))
            .toList(),
      );
    } else {
      // Fallback for unexpected format
      return ServiceCategoryResponse(
        success: json['success'] ?? false,
        data: [],
      );
    }
  }
}
