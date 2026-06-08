import 'dart:io';

import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

class UserRepositoryImpl implements UserRepository {
  final UserService userService;

  UserRepositoryImpl(this.userService);

  @override
  Future<void> deleteUser(String uid, String currentUserId) {
    return userService.deleteUser(uid, currentUserId);
  }

  @override
  Future<String> uploadUserImage(String uid, File imageFile) {
    return userService.uploadUserImage(uid, imageFile);
  }

  @override
  Stream<List<UserEntity>> getAllUsers() {
    return userService.streamUsers().map((users) => users.toList());
  }

  @override
  Future<void> updateUser(UserEntity user, String currentUserId) {
    return userService.updateUser(
      UserModel(
        uid: user.uid,
        name: user.name,
        email: user.email,
        age: user.age,
        imageUrl: user.imageUrl,
      ),
      currentUserId,
    );
  }
}
