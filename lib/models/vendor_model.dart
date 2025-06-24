import 'dart:convert';

class VendorModel {
  final int id;
  final String companyName;
  final String fullName;
  final String email;
  final String? logo;
  final bool isActive;
  final String createdAt;
  final String updatedAt;
  final String? logoUrl;

  VendorModel({
    required this.id,
    required this.companyName,
    required this.fullName,
    required this.email,
    this.logo,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.logoUrl,
  });

  factory VendorModel.fromJson(Map<String, dynamic> json) {
    return VendorModel(
      id: json['id'],
      companyName: json['company_name'] ?? '',
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      logo: json['logo'],
      isActive: json['is_active'] ?? false,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      logoUrl: json['logo_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_name': companyName,
      'full_name': fullName,
      'email': email,
      'logo': logo,
      'is_active': isActive,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'logo_url': logoUrl,
    };
  }

  @override
  String toString() {
    return 'VendorModel{id: $id, companyName: $companyName, fullName: $fullName, email: $email}';
  }

  static VendorModel? fromSharedPrefs(String? jsonString) {
    if (jsonString == null || jsonString.isEmpty) return null;
    try {
      return VendorModel.fromJson(jsonDecode(jsonString));
    } catch (e) {
      return null;
    }
  }
}
