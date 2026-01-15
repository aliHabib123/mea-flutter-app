class SearchResultModel {
  final String query;
  final SearchCountsModel counts;
  final SearchResultsModel results;

  SearchResultModel({
    required this.query,
    required this.counts,
    required this.results,
  });

  factory SearchResultModel.fromJson(Map<String, dynamic> json) {
    return SearchResultModel(
      query: json['query'] ?? '',
      counts: SearchCountsModel.fromJson(json['counts'] ?? {}),
      results: SearchResultsModel.fromJson(json['results'] ?? {}),
    );
  }
}

class SearchCountsModel {
  final int offers;
  final int media;
  final int reservations;
  final int saleItems;
  final int total;

  SearchCountsModel({
    required this.offers,
    required this.media,
    required this.reservations,
    required this.saleItems,
    required this.total,
  });

  factory SearchCountsModel.fromJson(Map<String, dynamic> json) {
    return SearchCountsModel(
      offers: json['offers'] ?? 0,
      media: json['media'] ?? 0,
      reservations: json['reservations'] ?? 0,
      saleItems: json['sale_items'] ?? 0,
      total: json['total'] ?? 0,
    );
  }
}

class SearchResultsModel {
  final List<OfferSearchResultModel> offers;
  final List<MediaSearchResultModel> media;
  final List<ReservationSearchResultModel> reservations;
  final List<SaleItemSearchResultModel> saleItems;

  SearchResultsModel({
    required this.offers,
    required this.media,
    required this.reservations,
    required this.saleItems,
  });

  factory SearchResultsModel.fromJson(Map<String, dynamic> json) {
    return SearchResultsModel(
      offers:
          json['offers'] != null
              ? List<OfferSearchResultModel>.from(
                json['offers'].map((x) => OfferSearchResultModel.fromJson(x)),
              )
              : [],
      media:
          json['media'] != null
              ? List<MediaSearchResultModel>.from(
                json['media'].map((x) => MediaSearchResultModel.fromJson(x)),
              )
              : [],
      reservations:
          json['reservations'] != null
              ? List<ReservationSearchResultModel>.from(
                json['reservations'].map(
                  (x) => ReservationSearchResultModel.fromJson(x),
                ),
              )
              : [],
      saleItems:
          json['sale_items'] != null
              ? List<SaleItemSearchResultModel>.from(
                json['sale_items'].map(
                  (x) => SaleItemSearchResultModel.fromJson(x),
                ),
              )
              : [],
    );
  }
}

class OfferSearchResultModel {
  final int id;
  final String title;
  final String? subtitle;
  final String text;
  final String image;
  final String imageUrl;
  final String companyName;
  final String companyLogo;
  final String companyLogoUrl;
  final String companyPhone;
  final String companyLocation;
  final String? companyMapUrl;
  final String? instagram;
  final String badgeText;
  final String badgeTextColor;
  final String badgeBgColor;
  final bool isActive;
  final int priority;
  final String createdAt;
  final String updatedAt;
  final List<OfferCategorySearchResult> categories;

  OfferSearchResultModel({
    required this.id,
    required this.title,
    this.subtitle,
    required this.text,
    required this.image,
    required this.imageUrl,
    required this.companyName,
    required this.companyLogo,
    required this.companyLogoUrl,
    required this.companyPhone,
    required this.companyLocation,
    this.companyMapUrl,
    this.instagram,
    required this.badgeText,
    required this.badgeTextColor,
    required this.badgeBgColor,
    required this.isActive,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
    required this.categories,
  });

  factory OfferSearchResultModel.fromJson(Map<String, dynamic> json) {
    return OfferSearchResultModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      subtitle: json['subtitle'],
      text: json['text'] ?? '',
      image: json['image'] ?? '',
      imageUrl: json['image_url'] ?? '',
      companyName: json['company_name'] ?? '',
      companyLogo: json['company_logo'] ?? '',
      companyLogoUrl: json['company_logo_url'] ?? '',
      companyPhone: json['company_phone'] ?? '',
      companyLocation: json['company_location'] ?? '',
      companyMapUrl: json['company_map_url'],
      instagram: json['instagram'],
      badgeText: json['badge_text'] ?? '',
      badgeTextColor: json['badge_text_color'] ?? '#000000',
      badgeBgColor: json['badge_bg_color'] ?? '#FFFFFF',
      isActive: json['is_active'] ?? true,
      priority: json['priority'] ?? 0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      categories:
          (json['categories'] as List<dynamic>? ?? [])
              .map((category) => OfferCategorySearchResult.fromJson(category))
              .toList(),
    );
  }
}

class OfferCategorySearchResult {
  final int id;
  final String name;
  final bool isActive;
  final int priority;
  final String createdAt;
  final String updatedAt;

  OfferCategorySearchResult({
    required this.id,
    required this.name,
    required this.isActive,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OfferCategorySearchResult.fromJson(Map<String, dynamic> json) {
    return OfferCategorySearchResult(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      isActive: json['is_active'] ?? true,
      priority: json['priority'] ?? 0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}

class MediaSearchResultModel {
  final int id;
  final String title;
  final String description;
  final String image;
  final String date;
  final int categoryId;
  final MediaCategoryInfo? category;

  MediaSearchResultModel({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.date,
    required this.categoryId,
    this.category,
  });

  factory MediaSearchResultModel.fromJson(Map<String, dynamic> json) {
    return MediaSearchResultModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      date: json['date'] ?? '',
      categoryId: json['category_id'] ?? 0,
      category:
          json['category'] != null
              ? MediaCategoryInfo.fromJson(json['category'])
              : null,
    );
  }
}

class MediaCategoryInfo {
  final int id;
  final String name;
  final String slug;

  MediaCategoryInfo({required this.id, required this.name, required this.slug});

  factory MediaCategoryInfo.fromJson(Map<String, dynamic> json) {
    return MediaCategoryInfo(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
    );
  }
}

class ReservationSearchResultModel {
  final int id;
  final String title;
  final String description;
  final String image;
  final String seatmapImage;
  final String? date;
  final List<ReservationTableInfo> tables;

  ReservationSearchResultModel({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.seatmapImage,
    this.date,
    required this.tables,
  });

  factory ReservationSearchResultModel.fromJson(Map<String, dynamic> json) {
    return ReservationSearchResultModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      seatmapImage: json['seatmap_image'] ?? '',
      date: json['date'],
      tables:
          json['tables'] != null
              ? List<ReservationTableInfo>.from(
                json['tables'].map((x) => ReservationTableInfo.fromJson(x)),
              )
              : [],
    );
  }
}

class ReservationTableInfo {
  final int id;
  final String name;
  final int capacity;
  final double? positionX;
  final double? positionY;

  ReservationTableInfo({
    required this.id,
    required this.name,
    required this.capacity,
    this.positionX,
    this.positionY,
  });

  factory ReservationTableInfo.fromJson(Map<String, dynamic> json) {
    return ReservationTableInfo(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      capacity: json['capacity'] ?? 0,
      positionX:
          json['position_x'] != null
              ? (json['position_x'] as num).toDouble()
              : null,
      positionY:
          json['position_y'] != null
              ? (json['position_y'] as num).toDouble()
              : null,
    );
  }
}

class SaleItemSearchResultModel {
  final int id;
  final String title;
  final String description;
  final String price;
  final String contactPhone;
  final String contactEmail;
  final String location;
  final List<String> imageUrls;
  final bool isSold;
  final SaleCategoryInfo? category;
  final SaleUserInfo? user;

  SaleItemSearchResultModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.contactPhone,
    required this.contactEmail,
    required this.location,
    required this.imageUrls,
    required this.isSold,
    this.category,
    this.user,
  });

  factory SaleItemSearchResultModel.fromJson(Map<String, dynamic> json) {
    return SaleItemSearchResultModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      price: json['price'] ?? '0.00',
      contactPhone: json['contact_phone'] ?? '',
      contactEmail: json['contact_email'] ?? '',
      location: json['location'] ?? '',
      imageUrls:
          json['image_urls'] != null
              ? List<String>.from(json['image_urls'])
              : [],
      isSold: json['is_sold'] ?? false,
      category:
          json['category'] != null
              ? SaleCategoryInfo.fromJson(json['category'])
              : null,
      user: json['user'] != null ? SaleUserInfo.fromJson(json['user']) : null,
    );
  }
}

class SaleCategoryInfo {
  final int id;
  final String name;
  final String slug;
  final String? description;
  final String? imageUrl;

  SaleCategoryInfo({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.imageUrl,
  });

  factory SaleCategoryInfo.fromJson(Map<String, dynamic> json) {
    return SaleCategoryInfo(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'],
      imageUrl: json['image_url'],
    );
  }
}

class SaleUserInfo {
  final int id;
  final String name;
  final String email;
  final String? mobile;
  final String? profilePictureUrl;

  SaleUserInfo({
    required this.id,
    required this.name,
    required this.email,
    this.mobile,
    this.profilePictureUrl,
  });

  factory SaleUserInfo.fromJson(Map<String, dynamic> json) {
    return SaleUserInfo(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      mobile: json['mobile'],
      profilePictureUrl: json['profile_picture_url'],
    );
  }
}
