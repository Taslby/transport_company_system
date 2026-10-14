enum AppRole {
  admin,
  driver,
  customer;

  static AppRole fromJson(String? value) {
    return AppRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => AppRole.customer,
    );
  }
}

class AppUser {
  const AppUser({
    required this.fullName,
    required this.companyName,
    required this.email,
    required this.password,
    required this.role,
    required this.status,
    required this.createdAt,
  });

  factory AppUser.fromJson(Map<String, Object?> json) {
    return AppUser(
      fullName: json['fullName'] as String? ?? '',
      companyName: json['companyName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      password: json['password'] as String? ?? '',
      role: AppRole.fromJson(json['role'] as String?),
      status: json['status'] as String? ?? 'pending',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  final String fullName;
  final String companyName;
  final String email;
  final String password;
  final AppRole role;
  final String status;
  final DateTime createdAt;

  Map<String, Object?> toJson() {
    return {
      'fullName': fullName,
      'companyName': companyName,
      'email': email,
      'password': password,
      'role': role.name,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
