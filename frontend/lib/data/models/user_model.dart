enum UserRole {
  superuser,
  admin,
  user,
  viewer;

  static UserRole fromString(String? s) => UserRole.values
      .firstWhere((r) => r.name == s, orElse: () => UserRole.viewer);

  String get label => switch (this) {
        UserRole.superuser => 'Super User',
        UserRole.admin => 'Admin',
        UserRole.user => 'User',
        UserRole.viewer => 'Viewer',
      };

  // Hak akses (server juga memeriksa hal yang sama)
  bool get isAdmin => this == UserRole.superuser || this == UserRole.admin;
  bool get canInput => isAdmin || this == UserRole.user;
  bool get canEdit => isAdmin;
  bool get canDelete => isAdmin;
  bool get canManageAccounts => this == UserRole.superuser;
}

class UserModel {
  final int id;
  final String email;
  final String name;
  final UserRole role;

  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: (json['id'] as num).toInt(),
        email: json['email'] as String,
        name: (json['name'] ?? json['email']) as String,
        role: UserRole.fromString(json['role'] as String?),
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'email': email, 'name': name, 'role': role.name};
}
