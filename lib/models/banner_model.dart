import 'package:flutter/foundation.dart';

class BannerModel {
  final int id;
  final String image;
  final String imageUrl;
  final String? title;
  final String? subtitle;
  final String? button;
  final String? buttonLink;
  final int bannerLocationId;
  final bool isActive;
  final int priority;
  final DateTime createdAt;
  final DateTime updatedAt;

  BannerModel({
    required this.id,
    required this.image,
    required this.imageUrl,
    this.title,
    this.subtitle,
    this.button,
    this.buttonLink,
    required this.bannerLocationId,
    required this.isActive,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id'],
      image: json['image'],
      imageUrl: json['image_url'],
      title: json['title'],
      subtitle: json['subtitle'],
      button: json['button'],
      buttonLink: json['button_link'],
      bannerLocationId: json['banner_location_id'],
      isActive: json['is_active'],
      priority: json['priority'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  @override
  String toString() {
    return 'BannerModel{id: $id, title: $title, imageUrl: $imageUrl}';
  }
}
