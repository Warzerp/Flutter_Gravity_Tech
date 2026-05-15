class User {
  final int id;
  final String nombre;
  final String email;
  final String rol;

  User({
    required this.id,
    required this.nombre,
    required this.email,
    required this.rol,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      nombre: json['nombre'] as String? ?? json['name'] as String? ?? '', // Support 'name' if backend uses it
      email: json['email'] as String,
      rol: json['rol'] as String? ?? json['role'] as String? ?? 'user', // Support 'role' if backend uses it
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'email': email,
      'rol': rol,
    };
  }
}
