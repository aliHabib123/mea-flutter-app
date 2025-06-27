// Visit model for vendor business portal

class VisitModel {
  final int id;
  final String fullName;
  final String phoneNumber;
  final String email;
  final DateTime visitDate;

  VisitModel({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.visitDate,
  });

  factory VisitModel.fromJson(Map<String, dynamic> json) {
    return VisitModel(
      id: json['id'] ?? 0,
      fullName: json['full_name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      email: json['email'] ?? '',
      visitDate: json['visit_date'] != null 
        ? DateTime.parse(json['visit_date']) 
        : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'email': email,
      'visit_date': visitDate.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'VisitModel{id: $id, fullName: $fullName, email: $email, visitDate: $visitDate}';
  }
}
