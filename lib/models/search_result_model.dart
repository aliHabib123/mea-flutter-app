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
      offers: json['offers'] != null
          ? List<OfferSearchResultModel>.from(
              json['offers'].map((x) => OfferSearchResultModel.fromJson(x)))
          : [],
      media: json['media'] != null
          ? List<MediaSearchResultModel>.from(
              json['media'].map((x) => MediaSearchResultModel.fromJson(x)))
          : [],
      reservations: json['reservations'] != null
          ? List<ReservationSearchResultModel>.from(
              json['reservations'].map((x) => ReservationSearchResultModel.fromJson(x)))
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

  OfferSearchResultModel({
    required this.id,
    required this.title,
    required this.text,
    required this.image,
    required this.companyName,
    required this.badgeText,
  });

  factory OfferSearchResultModel.fromJson(Map<String, dynamic> json) {
    return OfferSearchResultModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      text: json['text'] ?? '',
      image: json['image'] ?? '',
      companyName: json['company_name'] ?? '',
      badgeText: json['badge_text'] ?? '',
    );
  }
}

class MediaSearchResultModel {
  final int id;
  final String title;
  final String description;
  final String image;
  final String date;

  MediaSearchResultModel({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.date,
  });

  factory MediaSearchResultModel.fromJson(Map<String, dynamic> json) {
    return MediaSearchResultModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      date: json['date'] ?? '',
    );
  }
}

class ReservationSearchResultModel {
  final int id;
  final String title;
  final String description;
  final String image;
  final String seatmapImage;
  final String date;

  ReservationSearchResultModel({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.seatmapImage,
    required this.date,
  });

  factory ReservationSearchResultModel.fromJson(Map<String, dynamic> json) {
    return ReservationSearchResultModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      seatmapImage: json['seatmap_image'] ?? '',
      date: json['date'] ?? '',
    );
  }
}
