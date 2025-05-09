/// Model class for sale items
class SaleItemModel {
  final int id;
  final String title;
  final String description;
  final String price;
  final String? contactPhone;
  final String? contactEmail;
  final String? location;
  final int userId;
  final int saleCategoryId;
  final List<String> images;
  final List<String> imageUrls;
  final bool isActive;
  final bool isSold;
  final bool isFeatured;
  final int priority;
  final String status;
  final String createdAt;
  final String updatedAt;
  final CategoryModel? category;

  SaleItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.contactPhone,
    required this.contactEmail,
    required this.location,
    required this.userId,
    required this.saleCategoryId,
    required this.images,
    required this.imageUrls,
    required this.isActive,
    required this.isSold,
    required this.isFeatured,
    required this.priority,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.category,
  });

  /// Create a SaleItemModel from JSON
  factory SaleItemModel.fromJson(Map<String, dynamic> json) {
    return SaleItemModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      price: json['price'],
      contactPhone: json['contact_phone'] ?? '',
      contactEmail: json['contact_email'] ?? '',
      location: json['location'] ?? '',
      userId: json['user_id'],
      saleCategoryId: json['sale_category_id'],
      images: List<String>.from(json['images']),
      imageUrls: List<String>.from(json['image_urls']),
      isActive: json['is_active'],
      isSold: json['is_sold'],
      isFeatured: json['is_featured'],
      priority: json['priority'],
      status: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      category: json['category'] != null 
          ? CategoryModel.fromJson(json['category']) 
          : null,
    );
  }

  /// Convert SaleItemModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'contact_phone': contactPhone,
      'contact_email': contactEmail,
      'location': location,
      'user_id': userId,
      'sale_category_id': saleCategoryId,
      'images': images,
      'image_urls': imageUrls,
      'is_active': isActive,
      'is_sold': isSold,
      'is_featured': isFeatured,
      'priority': priority,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'category': category?.toJson(),
    };
  }
}

/// Model class for sale item categories
class CategoryModel {
  final int id;
  final String name;
  final String slug;
  final String description;
  final String? image;
  final String? imageUrl;
  final bool isActive;
  final bool featured;
  final int priority;
  final String createdAt;
  final String updatedAt;

  CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    this.image,
    this.imageUrl,
    required this.isActive,
    required this.featured,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create a CategoryModel from JSON
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'],
      name: json['name'],
      slug: json['slug'],
      description: json['description'],
      image: json['image'],
      imageUrl: json['image_url'],
      isActive: json['is_active'],
      featured: json['featured'],
      priority: json['priority'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  /// Convert CategoryModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'image': image,
      'image_url': imageUrl,
      'is_active': isActive,
      'featured': featured,
      'priority': priority,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
