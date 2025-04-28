import 'dart:convert';

class SalesItemModel {
  final int id;
  final String title;
  final String description;
  final double price;
  final List<String> imageUrls;
  final DateTime createdAt;
  final String status;
  final String? contactPhone;
  final String? contactEmail;
  final String? location;
  final int? categoryId;
  final String? categoryName;

  SalesItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrls,
    required this.createdAt,
    required this.status,
    this.contactPhone,
    this.contactEmail,
    this.location,
    this.categoryId,
    this.categoryName,
  });

  factory SalesItemModel.fromJson(Map<String, dynamic> json) {
    // Parse price - handle both string and numeric formats
    double parsePrice(dynamic price) {
      if (price is int) {
        return price.toDouble();
      } else if (price is double) {
        return price;
      } else if (price is String) {
        return double.tryParse(price) ?? 0.0;
      }
      return 0.0;
    }
    
    // Parse images - handle both string (JSON) and array formats
    List<String> parseImages(dynamic images) {
      if (images is List) {
        return List<String>.from(images);
      } else if (images is String) {
        try {
          // Try to parse as JSON string
          final List<dynamic> parsed = jsonDecode(images);
          return List<String>.from(parsed);
        } catch (e) {
          // If parsing fails, return single item list
          return [images];
        }
      }
      return [];
    }
    
    // Get image URLs if available, otherwise use images
    final imageUrls = json['image_urls'] != null 
        ? parseImages(json['image_urls']) 
        : parseImages(json['images']);
    
    // Parse category data if available
    int? categoryId;
    String? categoryName;
    if (json['category'] != null && json['category'] is Map<String, dynamic>) {
      final category = json['category'] as Map<String, dynamic>;
      categoryId = category['id'];
      categoryName = category['name'];
    }
    
    return SalesItemModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      price: parsePrice(json['price']),
      imageUrls: imageUrls,
      createdAt: DateTime.parse(json['created_at']),
      status: json['status'] ?? 'pending',
      contactPhone: json['contact_phone'],
      contactEmail: json['contact_email'],
      location: json['location'],
      categoryId: categoryId ?? json['sale_category_id'],
      categoryName: categoryName,
    );
  }
}
