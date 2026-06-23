import '../../domain/entities/auth_user.dart';

class AuthUserModel extends AuthUser {
  // creation du modèle AuthUserModel qui étend l'entité AuthUser
  AuthUserModel({
    required super.userId,
    required super.email,
    required super.name,
    required super.imageUrl,
    required super.role,
  });

  // méthode pour convertir une instance de AuthUserModel en Json
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'email': email,
      'name': name,
      'imageUrl': imageUrl,
      'role': role,
    };
  }

  // factory method pour créer une instance de AuthUserModel à partir d'un Json
  factory AuthUserModel.fromJson(String id, Map<String, dynamic> json) {
    return AuthUserModel(
      userId: id,
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      role: json["role"] ?? "user",
    );
  }
}
