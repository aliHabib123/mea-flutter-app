/// Model representing a user in the application
class UserModel {
  final int id;
  final String name;
  final String email;
  final String? username;
  final String? staffNumber;
  final String? address;
  final String? mobile;
  final String userType;
  final List<String> roles;
  final List<String> permissions;
  final String? profilePicture;
  final String? profilePictureUrl;
  
  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.username,
    this.staffNumber,
    this.address,
    this.mobile,
    required this.userType,
    required this.roles,
    required this.permissions,
    this.profilePicture,
    this.profilePictureUrl,
  });
  
  /// Create a user model from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Extract roles from the roles array
    List<String> roles = [];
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
    
    // Extract permissions from the permissions array
    List<String> permissions = [];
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
    
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      username: json['username'],
      staffNumber: json['staff_number'],
      address: json['address'],
      mobile: json['mobile'],
      userType: json['user_type'] ?? json['user_type_id']?.toString() ?? 'unknown',
      roles: roles,
      permissions: permissions,
      profilePicture: json['profile_picture'],
      profilePictureUrl: json['profile_picture_url'],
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
      'user_type': userType,
      'roles': roles,
      'permissions': permissions,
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
    String? userType,
    List<String>? roles,
    List<String>? permissions,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      username: username ?? this.username,
      staffNumber: staffNumber ?? this.staffNumber,
      address: address ?? this.address,
      mobile: mobile ?? this.mobile,
      userType: userType ?? this.userType,
      roles: roles ?? this.roles,
      permissions: permissions ?? this.permissions,
    );
  }
}
