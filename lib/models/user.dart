class User {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String phone;
  final String address;
  final String role; // 'customer' or 'manager'
  final String createdAt;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.address,
    required this.role,
    required this.createdAt,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      password: map['password'],
      phone: map['phone'],
      address: map['address'],
      role: map['role'],
      createdAt: map['createdAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
      'address': address,
      'role': role,
      'createdAt': createdAt,
    };
  }

  bool get isManager => role == 'manager';
  bool get isCustomer => role == 'customer';
}
