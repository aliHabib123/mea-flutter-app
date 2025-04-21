class ReservationModel {
  final int id;
  final String title;
  final String description;
  final String? date;
  final String imageUrl;
  final String seatmapImageUrl;
  final List<ReservationTableModel> tables;

  ReservationModel({
    required this.id,
    required this.title,
    required this.description,
    this.date,
    required this.imageUrl,
    required this.seatmapImageUrl,
    required this.tables,
  });

  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    return ReservationModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      date: json['date'],
      imageUrl: json['image_url'],
      seatmapImageUrl: json['seatmap_image_url'],
      tables: (json['tables'] as List)
          .map((table) => ReservationTableModel.fromJson(table))
          .toList(),
    );
  }
}

class ReservationTableModel {
  final int id;
  final String name;
  final int capacity;
  final double? positionX;
  final double? positionY;

  ReservationTableModel({
    required this.id,
    required this.name,
    required this.capacity,
    this.positionX,
    this.positionY,
  });

  factory ReservationTableModel.fromJson(Map<String, dynamic> json) {
    return ReservationTableModel(
      id: json['id'],
      name: json['name'],
      capacity: json['capacity'],
      positionX: json['position_x'] != null ? json['position_x'].toDouble() : null,
      positionY: json['position_y'] != null ? json['position_y'].toDouble() : null,
    );
  }
}
