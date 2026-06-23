class UserApp {
  final String userId; // = AuthUser.id
  final String displayName;
  final String? bio;
  final String? avatarUrl;
  final DateTime createdAt;
  final int followersCount;
  final int followingCount;

  UserApp({
    required this.userId,
    required this.displayName,
    this.bio,
    this.avatarUrl,
    required this.createdAt,
    this.followersCount = 0,
    this.followingCount = 0,
  });

  UserApp copyWith({
    String? userId,
    String? displayName,
    String? bio,
    String? avatarUrl,
    DateTime? createdAt,
    int? followersCount,
    int? followingCount,
  }) {
    return UserApp(
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
    );
  }
}
