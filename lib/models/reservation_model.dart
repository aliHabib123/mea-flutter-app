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
      tables:
          (json['tables'] as List)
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
  final bool isAvailable;
  final List<ReservationInfo> reservations;

  ReservationTableModel({
    required this.id,
    required this.name,
    required this.capacity,
    this.positionX,
    this.positionY,
    this.isAvailable = true,
    this.reservations = const [],
  });

  factory ReservationTableModel.fromJson(Map<String, dynamic> json) {
    List<ReservationInfo> reservationsList = [];
    if (json.containsKey('reservations') && json['reservations'] != null) {
      reservationsList = (json['reservations'] as List)
          .map((reservation) => ReservationInfo.fromJson(reservation))
          .toList();
    }
    
    return ReservationTableModel(
      id: json['id'],
      name: json['name'],
      capacity: json['capacity'],
      positionX: json['position_x']?.toDouble(),
      positionY: json['position_y']?.toDouble(),
      isAvailable: json['is_available'] ?? true,
      reservations: reservationsList,
    );
  }
}

class ReservationInfo {
  final int id;
  final int? user_id; // Added user_id field
  final String userName;
  final List<String> guestsNames;
  final int numberOfGuests;
  final String reservationDate;
  final String status;
  final String? specialRequests;

  ReservationInfo({
    required this.id,
    this.user_id,
    required this.userName,
    required this.guestsNames,
    required this.numberOfGuests,
    required this.reservationDate,
    required this.status,
    this.specialRequests,
  });

  factory ReservationInfo.fromJson(Map<String, dynamic> json) {
    return ReservationInfo(
      id: json['id'],
      user_id: json['user_id'],
      userName: json['user_name'],
      guestsNames: List<String>.from(json['guests_names']),
      numberOfGuests: json['number_of_guests'],
      reservationDate: json['reservation_date'],
      status: json['status'],
      specialRequests: json['special_requests'],
    );
  }
}
