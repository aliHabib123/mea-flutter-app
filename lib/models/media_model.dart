class MediaModel {
  final int id;
  final String title;
  final String description;
  final String image;
  final String imageUrl;
  final String date;
  final int mediaCategoryId;
  final bool isActive;
  final bool featured;
  final int priority;
  final MediaCategoryModel category;

  MediaModel({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.imageUrl,
    required this.date,
    required this.mediaCategoryId,
    required this.isActive,
    required this.featured,
    required this.priority,
    required this.category,
  });

  factory MediaModel.fromJson(Map<String, dynamic> json) {
    return MediaModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      image: json['image'],
      imageUrl: json['image_url'],
      date: json['date'],
      mediaCategoryId: json['media_category_id'],
      isActive: json['is_active'],
      featured: json['featured'],
      priority: json['priority'],
      category: MediaCategoryModel.fromJson(json['category']),
    );
  }
}

class MediaCategoryModel {
  final int id;
  final String name;
  final String slug;
  final bool isActive;
  final bool featured;
  final int priority;

  MediaCategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.isActive,
    required this.featured,
    required this.priority,
  });

  factory MediaCategoryModel.fromJson(Map<String, dynamic> json) {
    return MediaCategoryModel(
      id: json['id'],
      name: json['name'],
      slug: json['slug'],
      isActive: json['is_active'],
      featured: json['featured'],
      priority: json['priority'],
    );
  }
}

class MediaPaginationModel {
  final List<MediaModel> media;
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;

  MediaPaginationModel({
    required this.media,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
  });

  factory MediaPaginationModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    
    return MediaPaginationModel(
      media: (data['data'] as List)
          .map((item) => MediaModel.fromJson(item))
          .toList(),
      currentPage: data['current_page'],
      lastPage: data['last_page'],
      total: data['total'],
      perPage: data['per_page'],
    );
  }
}
