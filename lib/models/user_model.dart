import 'package:mea_mobile/models/user_type_model.dart';
import 'package:flutter/foundation.dart';

/// Model representing a user in the application
class UserModel {
  final int id;
  final String name;
  final String email;
  final String? username;
  final String? staffNumber;
  final String? address;
  final String? mobile;
  final String? gender;
  final String? bloodType;
  final int? userTypeId;
  final String userTypeString; // For backward compatibility
  final UserTypeModel? userType; // New field for the user_type object
  final String? userPosition; // User position (Y/C, J/C, etc.)
  final int? userPositionId; // User position ID
  final List<String>? roles; // Optional roles list
  final List<String>? permissions; // Optional permissions list
  final List<String> canAccess; // List of routes the user can access
  final String? profilePictureUrl;
  final String? signatureUrl;
  final int loyaltyPoints;
  
  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.username,
    this.staffNumber,
    this.address,
    this.mobile,
    this.gender,
    this.bloodType,
    this.userTypeId,
    required this.userTypeString,
    this.userType,
    this.userPosition,
    this.userPositionId,
    this.roles, // Now optional
    this.permissions, // Now optional
    required this.canAccess,
    this.profilePictureUrl,
    this.signatureUrl,
    this.loyaltyPoints = 0,
  });
  
  /// Create a user model from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Extract roles from the roles array (if present)
    List<String>? roles;
    if (json['roles'] != null) {
      try {
        roles = (json['roles'] as List)
            .map((role) => role['name'] as String)
            .toList();
      } catch (e) {
        // Handle case where roles might be a list of strings directly
        if (json['roles'] is List) {
          roles = List<String>.from(json['roles']);
        }
      }
    }
    
    // Extract permissions from the permissions array (if present)
    List<String>? permissions;
    if (json['permissions'] != null) {
      try {
        permissions = (json['permissions'] as List)
            .map((permission) => permission['name'] as String)
            .toList();
      } catch (e) {
        // Handle case where permissions might be a list of strings directly
        if (json['permissions'] is List) {
          permissions = List<String>.from(json['permissions']);
        }
      }
    }
    
    // Handle user_type object or id
    UserTypeModel? userTypeObj;
    if (json['user_type'] is Map<String, dynamic>) {
      userTypeObj = UserTypeModel.fromJson(json['user_type']);
      debugPrint('Parsed user_type object: ${userTypeObj.name}');
    } else if (json['user_type'] != null) {
      debugPrint('user_type is not a Map: ${json['user_type']}');
    }
    
    // Extract can_access array
    List<String> canAccess = [];
    if (json['can_access'] != null && json['can_access'] is List) {
      canAccess = List<String>.from(json['can_access']);
    }
    
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      username: json['username'],
      staffNumber: json['staff_number'],
      address: json['address'],
      mobile: json['mobile'],
      gender: json['gender'],
      bloodType: json['blood_type'],
      userTypeId: json['user_type_id'],
      userTypeString: userTypeObj?.name ?? json['user_type']?.toString() ?? json['user_type_id']?.toString() ?? 'unknown',
      userType: userTypeObj,
      // Handle user_position as either a string or an object with a name property
      userPosition: json['user_position'] is Map ? json['user_position']['name'] : json['user_position'],
      userPositionId: json['user_position_id'],
      roles: roles,
      permissions: permissions,
      canAccess: canAccess,
      profilePictureUrl: json['profile_picture_url'],
      signatureUrl: json['signature'],
      loyaltyPoints: json['loyalty_points'] ?? 0,
    );
  }
  
  /// Convert user model to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'username': username,
      'staff_number': staffNumber,
      'address': address,
      'mobile': mobile,
      'gender': gender,
      'blood_type': bloodType,
      'user_type_id': userTypeId,
      'user_type_string': userTypeString,
      'user_type': userType?.toJson(),
      'user_position': userPosition,
      'user_position_id': userPositionId,
      'roles': roles,
      'permissions': permissions,
      'can_access': canAccess,
      'profile_picture_url': profilePictureUrl,
      'signature': signatureUrl,
      'loyalty_points': loyaltyPoints,
    };
  }
  
  /// Create a copy of this user with updated fields
  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? username,
    String? staffNumber,
    String? address,
    String? mobile,
    int? userTypeId,
    String? userTypeString,
    UserTypeModel? userType,
    String? userPosition,
    int? userPositionId,
    List<String>? roles,
    List<String>? permissions,
    List<String>? canAccess,
    String? profilePictureUrl,
    int? loyaltyPoints,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      username: username ?? this.username,
      staffNumber: staffNumber ?? this.staffNumber,
      address: address ?? this.address,
      mobile: mobile ?? this.mobile,
      userTypeId: userTypeId ?? this.userTypeId,
      userTypeString: userTypeString ?? this.userTypeString,
      userType: userType ?? this.userType,
      userPosition: userPosition ?? this.userPosition,
      userPositionId: userPositionId ?? this.userPositionId,
      roles: roles ?? this.roles,
      permissions: permissions ?? this.permissions,
      canAccess: canAccess ?? this.canAccess,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      signatureUrl: signatureUrl,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
    );
  }
}
