
class User {
  final int? id;
  final String name;
  final String email;
  final String passwordHash;
  final String passwordSalt;
  final String role;
  final String? createdAt;

  const User({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.passwordSalt,
    this.role = 'user',
    this.createdAt,
  });

  // Mengubah data database menjadi objek User.
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      passwordHash: map['password_hash'] as String,
      passwordSalt: map['password_salt'] as String,
      role: map['role'] as String,
      createdAt: map['created_at'] as String?,
    );
  }

  // Mengubah objek User menjadi data untuk database.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password_hash': passwordHash,
      'password_salt': passwordSalt,
      'role': role,
      'created_at': createdAt,
    };
  }
}
