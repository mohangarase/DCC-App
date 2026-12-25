class UserModel {
  final String id;
  final String fullName;
  final String mobile;
  final String role;
  final String profilePhoto;
  final bool isActive;
  final DateTime? createdAt;

  UserModel({
    required this.id,
    required this.fullName,
    required this.mobile,
    required this.role,
    this.profilePhoto = '',
    this.isActive = true,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      mobile: (json['mobile'] ?? '').toString(),
      role: (json['role'] ?? 'student').toString(),
      profilePhoto: (json['profilePhoto'] ?? '').toString(),
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'mobile': mobile,
      'role': role,
      'profilePhoto': profilePhoto,
      'isActive': isActive,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
