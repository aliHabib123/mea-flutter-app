class ServiceCategoryModel {
  final int id;
  final String name;
  final String? image;
  final String imageUrl;
  final bool isActive;
  final int priority;
  final String? createdAt;
  final String? updatedAt;

  ServiceCategoryModel({
    required this.id,
    required this.name,
    required this.image,
    required this.imageUrl,
    required this.isActive,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ServiceCategoryModel.fromJson(Map<String, dynamic> json) {
    return ServiceCategoryModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      image: json['image'],
      imageUrl: json['image_url'] ?? '',
      isActive: json['is_active'] ?? false,
      priority: json['priority'] ?? 0,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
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
    return ServiceCategoryResponse(
      success: json['success'],
      data: (json['data'] as List)
          .map((item) => ServiceCategoryModel.fromJson(item))
          .toList(),
    );
  }
}
