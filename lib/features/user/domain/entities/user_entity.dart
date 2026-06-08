class UserEntity {
  final String uid;
  final String name;
  final String email;
  final String age;
  final String imageUrl;

  UserEntity({
    required this.uid,
    required this.name,
    required this.email,
    this.age = '',
    this.imageUrl = '',
  });
}
