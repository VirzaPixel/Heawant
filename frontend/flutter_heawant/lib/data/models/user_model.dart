class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? token;
  final bool isVerified;
  final String? ktpUrl;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.token,
    this.isVerified = false,
    this.ktpUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] ?? json['ID'] ?? '').toString(),
      name: json['name']?.toString() ?? 'User',
      email: json['email']?.toString() ?? '',
      role: (json['role']?.toString() ?? 'user').toLowerCase().trim(),
      token: json['token'],
      isVerified: json['is_verified'] ?? json['is_verified'] ?? false,
      ktpUrl: json['ktp_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'token': token,
      'is_verified': isVerified,
      'ktp_url': ktpUrl,
    };
  }

  bool get isAdmin => role.toLowerCase().trim() == 'admin';

  @override
  String toString() {
    return 'UserModel{id: $id, name: $name, email: $email, role: "$role", isAdmin: $isAdmin}';
  }
}
