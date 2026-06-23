class AuthUser {
  // creation de l'entité AuthUser avec les champs id, email et name
  final String userId;
  final String email;
  final String name;
  final String imageUrl;
  final String role;
  // creation du constructeur de l'entité AuthUser
  AuthUser({
    required this.userId,
    required this.email,
    required this.name,
    required this.imageUrl,
    required this.role,
  });
}
