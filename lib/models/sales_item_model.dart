class SalesItemModel {
  final int id;
  final String title;
  final String description;
  final double price;
  final List<String> imageUrls;
  final DateTime createdAt;
  final String status;
  final String? sellerName;
  final String? sellerEmail;
  final String? sellerPhone;

  SalesItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrls,
    required this.createdAt,
    required this.status,
    this.sellerName,
    this.sellerEmail,
    this.sellerPhone,
  });

  factory SalesItemModel.fromJson(Map<String, dynamic> json) {
    return SalesItemModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      price: (json['price'] is int) 
          ? (json['price'] as int).toDouble() 
          : json['price'],
      imageUrls: List<String>.from(json['images'] ?? []),
      createdAt: DateTime.parse(json['created_at']),
      status: json['status'] ?? 'pending',
      sellerName: json['seller_name'],
      sellerEmail: json['seller_email'],
      sellerPhone: json['seller_phone'],
    );
  }
}
