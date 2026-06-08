import 'dart:io';

import '../entities/user_entity.dart';

abstract class UserRepository {
  Stream<List<UserEntity>> getAllUsers();
  Future<void> updateUser(UserEntity user, String currentUserId);
  Future<void> deleteUser(String uid, String currentUserId);
  Future<String> uploadUserImage(String uid, File imageFile);
}
