import 'package:lelohub/features/user/domain/entities/user_app.dart';
import '../../domain/repositories/user_app_repository.dart';
import '../models/user_app_model.dart';
import '../services/user_app_firebase_service.dart';

class UserRepositoryImpl implements UserRepository {
  final UserFirestoreService service;

  UserRepositoryImpl(this.service);

  @override
  Future<void> createUserApp(UserApp userApp) async {
    final model = UserAppModel(
      userId: userApp.userId,
      displayName: userApp.displayName,
      bio: userApp.bio,
      avatarUrl: userApp.avatarUrl,
      createdAt: userApp.createdAt,
      followersCount: userApp.followersCount,
      followingCount: userApp.followingCount,
    );
    await service.setUser(model);
  }

  @override
  Future<void> deleteUserApp(String userAppId) async {
    await service.deletUser(userAppId);
  }

  @override
  Future<UserApp?> getUserApp(String userAppId) async {
    final model = await service.getUser(userAppId);
    return model; // UserModel étend UserProfile
  }

  @override
  Future<void> updateUserApp(UserApp userApp) async {
    final model = UserAppModel(
      userId: userApp.userId,
      displayName: userApp.displayName,
      bio: userApp.bio,
      avatarUrl: userApp.avatarUrl,
      createdAt: userApp.createdAt,
      followersCount: userApp.followersCount,
      followingCount: userApp.followingCount,
    );
    await service.updateUser(model);
  }

  @override
  Stream<UserApp?> watchUserApp(String userAppId) {
    return service.watchUser(userAppId);
  }

  @override
  Future<List<UserApp>> getAllUserApps({int limit = 50}) async {
    final models = await service.getAllUsers(limit: limit);
    return models;
  }

  @override
  Future<List<UserApp>> searchUserApps(String query, {int limit = 20}) async {
    if (query.isEmpty) return [];
    final models = await service.searchUsers(query, limit: limit);
    return models;
  }

  @override
  Future<List<UserApp>> getUserAppsByIds(List<String> userIds) async {
    if (userIds.isEmpty) return [];
    final models = await service.getUsersByIds(userIds);
    return models;
  }
}
