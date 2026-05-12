class User {
  int? id;
  String email;
  String password;
  String name;
  String role;
  String? departement;
  String? createdAt;

  User({
    this.id,
    required this.email,
    required this.password,
    required this.name,
    required this.role,
    this.departement,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'password': password,
      'name': name,
      'role': role,
      'departement': departement,
      'created_at': createdAt,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      email: map['email'],
      password: map['password'],
      name: map['name'],
      role: map['role'],
      departement: map['departement'],
      createdAt: map['created_at'],
    );
  }
}
