class OfferModel {
  final int id;
  final String title;
  final String? subtitle; // Added subtitle field, nullable
  final String text;
  final String image;
  final String badgeText;
  final String badgeTextColor;
  final String badgeBgColor;
  final String companyName;
  final String companyLogo;
  final String companyPhone;
  final String companyLocation;
  final String? companyMapUrl;
  final String? instagram; // Instagram handle, can be null or empty
  final bool isActive;
  final int priority;
  final String createdAt;
  final String updatedAt;
  final String imageUrl;
  final String companyLogoUrl;
  final List<OfferCategory> categories;

  OfferModel({
    required this.id,
    required this.title,
    this.subtitle,
    required this.text,
    required this.image,
    required this.badgeText,
    required this.badgeTextColor,
    required this.badgeBgColor,
    required this.companyName,
    required this.companyLogo,
    required this.companyPhone,
    required this.companyLocation,
    this.companyMapUrl,
    this.instagram,
    required this.isActive,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
    required this.imageUrl,
    required this.companyLogoUrl,
    required this.categories,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      id: json['id'],
      title: json['title'],
      subtitle: json['subtitle'],
      text: json['text'],
      image: json['image'] ?? '', // Handle null with empty string
      badgeText: json['badge_text'] ?? '',
      badgeTextColor: json['badge_text_color'] ?? '#000000',
      badgeBgColor: json['badge_bg_color'] ?? '#FFFFFF',
      companyName: json['company_name'],
      companyLogo: json['company_logo'],
      companyPhone: json['company_phone'],
      companyLocation: json['company_location'],
      companyMapUrl: json['company_map_url'], // Already nullable in model
      instagram: json['instagram'], // Nullable field
      isActive: json['is_active'],
      priority: json['priority'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      imageUrl: json['image_url'] ?? '', // Handle null with empty string
      companyLogoUrl: json['company_logo_url'] ?? '', // Handle null with empty string
      categories: (json['categories'] as List)
          .map((category) => OfferCategory.fromJson(category))
          .toList(),
    );
  }
}

class OfferCategory {
  final int id;
  final String name;
  final bool isActive;
  final int priority;
  final String createdAt;
  final String updatedAt;

  OfferCategory({
    required this.id,
    required this.name,
    required this.isActive,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OfferCategory.fromJson(Map<String, dynamic> json) {
    return OfferCategory(
      id: json['id'],
      name: json['name'],
      isActive: json['is_active'],
      priority: json['priority'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}

class OfferPagination {
  final int currentPage;
  final int lastPage;
  final String? nextPageUrl;
  final String? prevPageUrl;
  final int total;
  final List<OfferModel> offers;

  OfferPagination({
    required this.currentPage,
    required this.lastPage,
    this.nextPageUrl,
    this.prevPageUrl,
    required this.total,
    required this.offers,
  });

  factory OfferPagination.fromJson(Map<String, dynamic> json) {
    return OfferPagination(
      currentPage: json['current_page'],
      lastPage: json['last_page'],
      nextPageUrl: json['next_page_url'],
      prevPageUrl: json['prev_page_url'],
      total: json['total'],
      offers: (json['data'] as List).map((offer) => OfferModel.fromJson(offer)).toList(),
    );
  }
}
