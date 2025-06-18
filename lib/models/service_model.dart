import 'package:mea_mobile/models/service_category_model.dart';

class ServiceModel {
  final int id;
  final String title;
  final String text;
  final String? image;
  final String imageUrl;
  final double rating;
  final int ratingsCount;
  final String companyName;
  final String companyLocation;
  final String companyPhone;
  final String? instagram; // Instagram handle or profile URL
  final bool isActive;
  final int priority;
  final String? createdAt;
  final String? updatedAt;
  final List<ServiceCategoryModel> categories;

  ServiceModel({
    required this.id,
    required this.title,
    required this.text,
    this.image,
    required this.imageUrl,
    required this.rating,
    required this.ratingsCount,
    required this.companyName,
    required this.companyLocation,
    required this.companyPhone,
    this.instagram,
    required this.isActive,
    required this.priority,
    this.createdAt,
    this.updatedAt,
    required this.categories,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    List<ServiceCategoryModel> categories = [];
    if (json['categories'] != null) {
      categories = List<ServiceCategoryModel>.from(
        (json['categories'] as List).map(
          (category) => ServiceCategoryModel.fromJson(category),
        ),
      );
    }

    // Safely handle rating conversion
    double rating = 0.0;
    if (json['average_rating'] != null) {
      try {
        rating = double.parse(json['average_rating'].toString());
      } catch (e) {
        // If parsing fails, default to 0.0
      }
    }

    return ServiceModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      text: json['text'] ?? '',
      image: json['image'], // Already nullable in model definition
      imageUrl: json['image_url'] ?? '',
      rating: rating,
      ratingsCount: json['ratings_count'] ?? 0,
      companyName: json['company_name'] ?? '',
      companyLocation: json['company_location'] ?? '',
      companyPhone: json['company_phone'] ?? '',
      instagram: json['instagram'],
      isActive: json['is_active'] ?? true,
      priority: json['priority'] ?? 0,
      createdAt: json['created_at'], // Already nullable in model definition
      updatedAt: json['updated_at'], // Already nullable in model definition
      categories: categories,
    );
  }
}

class ServiceResponse {
  final bool success;
  final ServicePaginatedData data;

  ServiceResponse({
    required this.success,
    required this.data,
  });

  factory ServiceResponse.fromJson(Map<String, dynamic> json) {
    return ServiceResponse(
      success: json['success'] ?? false,
      data: ServicePaginatedData.fromJson(json['data'] ?? {}),
    );
  }
}

class ServicePaginatedData {
  final int currentPage;
  final List<ServiceModel> data;
  final String firstPageUrl;
  final int from;
  final int lastPage;
  final String lastPageUrl;
  final String? nextPageUrl;
  final String path;
  final int perPage;
  final String? prevPageUrl;
  final int to;
  final int total;

  ServicePaginatedData({
    required this.currentPage,
    required this.data,
    required this.firstPageUrl,
    required this.from,
    required this.lastPage,
    required this.lastPageUrl,
    this.nextPageUrl,
    required this.path,
    required this.perPage,
    this.prevPageUrl,
    required this.to,
    required this.total,
  });

  factory ServicePaginatedData.fromJson(Map<String, dynamic> json) {
    List<ServiceModel> services = [];
    if (json['data'] != null) {
      services = List<ServiceModel>.from(
        (json['data'] as List).map(
          (service) => ServiceModel.fromJson(service),
        ),
      );
    }

    return ServicePaginatedData(
      currentPage: json['current_page'] ?? 1,
      data: services,
      firstPageUrl: json['first_page_url'] ?? '',
      from: json['from'] ?? 0,
      lastPage: json['last_page'] ?? 0,
      lastPageUrl: json['last_page_url'] ?? '',
      nextPageUrl: json['next_page_url'],
      path: json['path'] ?? '',
      perPage: json['per_page'] ?? 10,
      prevPageUrl: json['prev_page_url'],
      to: json['to'] ?? 0,
      total: json['total'] ?? 0,
    );
  }
}
