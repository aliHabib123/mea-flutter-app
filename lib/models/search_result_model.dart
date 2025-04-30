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
  final int total;

  SearchCountsModel({
    required this.offers,
    required this.media,
    required this.reservations,
    required this.total,
  });

  factory SearchCountsModel.fromJson(Map<String, dynamic> json) {
    return SearchCountsModel(
      offers: json['offers'] ?? 0,
      media: json['media'] ?? 0,
      reservations: json['reservations'] ?? 0,
      total: json['total'] ?? 0,
    );
  }
}

class SearchResultsModel {
  final List<OfferSearchResultModel> offers;
  final List<MediaSearchResultModel> media;
  final List<ReservationSearchResultModel> reservations;

  SearchResultsModel({
    required this.offers,
    required this.media,
    required this.reservations,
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
    );
  }
}

class OfferSearchResultModel {
  final int id;
  final String title;
  final String text;
  final String image;
  final String companyName;
  final String badgeText;
  final String badgeTextColor;
  final String badgeBgColor;

  OfferSearchResultModel({
    required this.id,
    required this.title,
    required this.text,
    required this.image,
    required this.companyName,
    required this.badgeText,
    required this.badgeTextColor,
    required this.badgeBgColor,
  });

  factory OfferSearchResultModel.fromJson(Map<String, dynamic> json) {
    return OfferSearchResultModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      text: json['text'] ?? '',
      image: json['image'] ?? '',
      companyName: json['company_name'] ?? '',
      badgeText: json['badge_text'] ?? '',
      badgeTextColor: json['badge_text_color'] ?? '#000000',
      badgeBgColor: json['badge_bg_color'] ?? '#FFFFFF',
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
      category: json['category'] != null 
          ? MediaCategoryInfo.fromJson(json['category']) 
          : null,
    );
  }
}

class MediaCategoryInfo {
  final int id;
  final String name;
  final String slug;

  MediaCategoryInfo({
    required this.id,
    required this.name,
    required this.slug,
  });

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
      tables: json['tables'] != null
          ? List<ReservationTableInfo>.from(
              json['tables'].map((x) => ReservationTableInfo.fromJson(x)))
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
      positionX: json['position_x'] != null ? (json['position_x'] as num).toDouble() : null,
      positionY: json['position_y'] != null ? (json['position_y'] as num).toDouble() : null,
    );
  }
}
