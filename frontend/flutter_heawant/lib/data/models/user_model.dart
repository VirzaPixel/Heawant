class UserModel {
  final int id;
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
    // Debug print
    print('📦 UserModel.fromJson called with:');
    print('   - id: ${json['id']}');
    print('   - name: ${json['name']}');
    print('   - email: ${json['email']}');
    print('   - role: ${json['role']}');
    print('   - role type: ${json['role']?.runtimeType}');

    return UserModel(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? 'User',
      email: json['email']?.toString() ?? '',
      role: (json['role']?.toString() ?? 'user').toLowerCase().trim(),
      token: json['token'],
      isVerified: json['is_verified'] ?? false,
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
