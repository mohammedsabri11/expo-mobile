import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String email;
  final String role;
  final String? fullNameAr;
  final String? fullNameEn;
  final String? phone;
  final String? avatar;
  final bool isActive;
  final bool isVerified;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.role,
    this.fullNameAr,
    this.fullNameEn,
    this.phone,
    this.avatar,
    this.isActive = true,
    this.isVerified = false,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final profile = json['profile'];
    return UserModel(
      id: json['id']?.toString() ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'tenant',
      fullNameAr: json['fullNameAr'] ?? json['full_name_ar'] ?? profile?['fullNameAr'] ?? profile?['full_name_ar'],
      fullNameEn: json['fullNameEn'] ?? json['full_name_en'] ?? profile?['fullNameEn'] ?? profile?['full_name_en'],
      phone: json['phone'] ?? profile?['phone'],
      avatar: json['avatar'] ?? json['avatarUrl'] ?? profile?['avatarUrl'] ?? profile?['avatar_url'],
      isActive: json['isActive'] ?? json['is_active'] ?? true,
      isVerified: json['isVerified'] ?? json['is_verified'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : json['created_at'] != null
              ? DateTime.tryParse(json['created_at'])
              : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : json['updated_at'] != null
              ? DateTime.tryParse(json['updated_at'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'role': role,
      'fullNameAr': fullNameAr,
      'fullNameEn': fullNameEn,
      'phone': phone,
      'avatar': avatar,
      'isActive': isActive,
      'isVerified': isVerified,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  String get displayName => fullNameAr ?? fullNameEn ?? email;

  String get roleLabel {
    switch (role) {
      case 'admin':
        return 'مدير';
      case 'investor':
        return 'مستثمر';
      case 'operator':
        return 'مشغل';
      case 'tenant':
        return 'مستأجر';
      default:
        return role;
    }
  }

  bool get isTenant => role == 'tenant';
  bool get isInvestor => role == 'investor';
  bool get isOperator => role == 'operator';
  bool get isAdmin => role == 'admin';

  @override
  List<Object?> get props => [
        id,
        email,
        role,
        fullNameAr,
        fullNameEn,
        phone,
        avatar,
        isActive,
        isVerified,
        createdAt,
        updatedAt,
      ];
}
