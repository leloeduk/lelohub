// lib/features/user/data/models/user_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user_app.dart';

class UserAppModel extends UserApp {
  UserAppModel({
    required super.userId,
    required super.displayName,
    super.bio,
    super.avatarUrl,
    required super.createdAt,
    super.followersCount,
    super.followingCount,
  });

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'displayName': displayName,
    'bio': bio,
    'avatarUrl': avatarUrl,
    'createdAt': Timestamp.fromDate(createdAt),
    'followersCount': followersCount,
    'followingCount': followingCount,
  };

  factory UserAppModel.fromJson(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return UserAppModel(
      userId: doc.id,
      displayName: data['displayName'] ?? '',
      bio: data['bio'],
      avatarUrl: data['avatarUrl'],
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      followersCount: data['followersCount'] ?? 0,
      followingCount: data['followingCount'] ?? 0,
    );
  }
}
