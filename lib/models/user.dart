class User {
  final int id;
  String username;
  String email;
  String? phone;
  String? address;
  String? avatarUrl;
  double balance;
  String role;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.phone,
    this.address,
    this.avatarUrl,
    this.balance = 0.0,
    this.role = 'USER',
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      address: json['address'],
      avatarUrl: json['avatar_url'] ?? '',
      balance: (json['balance'] ?? 0).toDouble(),
      role: json['role'] ?? 'USER',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'phone': phone,
      'address': address,
      'avatar_url': avatarUrl,
      'balance': balance,
      'role': role,
    };
  }
}