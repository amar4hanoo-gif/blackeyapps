class User {
  final String token;
  final String username;
  final String employeeName;
  final String role;
  final List<String> permissions;

  User({
    required this.token,
    required this.username,
    required this.employeeName,
    required this.role,
    required this.permissions,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      token: json['token']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      employeeName: json['employeeName']?.toString() ?? '',
      role: json['role']?.toString() ?? 'User',
      permissions: (json['permissions'] as List?)
          ?.map((e) => e.toString())
          .toList() ?? [],
    );
  }
}