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
    return UserModel(
      id: json['id']?.toString() ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'tenant',
      fullNameAr: json['fullNameAr'] ?? json['full_name_ar'] ?? json['profile']?['fullNameAr'],
      fullNameEn: json['fullNameEn'] ?? json['full_name_en'] ?? json['profile']?['fullNameEn'],
      phone: json['phone'] ?? json['profile']?['phone'],
      avatar: json['avatar'] ?? json['profile']?['avatar'],
      isActive: json['isActive'] ?? json['is_active'] ?? true,
      isVerified: json['isVerified'] ?? json['is_verified'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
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
      case 'operator':
        return 'مشغل';
      case 'tenant':
        return 'مستأجر';
      default:
        return role;
    }
  }

  bool get isTenant => role == 'tenant';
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
