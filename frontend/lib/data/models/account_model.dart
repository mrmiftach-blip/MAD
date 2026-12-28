import 'user_model.dart';

/// Akun di menu Akun (khusus Super User).
class AccountModel {
  final int id;
  final String email;
  final String name;
  final UserRole role;
  final bool isActive;

  const AccountModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    required this.isActive,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) => AccountModel(
        id: (json['id'] as num).toInt(),
        email: json['email'] as String,
        name: json['name'] as String,
        role: UserRole.fromString(json['role'] as String?),
        isActive: json['is_active'] as bool,
      );
}
