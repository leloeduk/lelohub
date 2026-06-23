import 'package:lelohub/features/user/domain/entities/user_app.dart';

abstract class UserRepository {
  Future<UserApp?> getUserApp(String userAppId);
  Future<void> createUserApp(UserApp userApp);
  Future<void> updateUserApp(UserApp userApp);
  Future<void> deleteUserApp(String userAppId); // si besoin
  // Optionnel : stream en temps réel
  Stream<UserApp?> watchUserApp(String userAppId);
  Future<List<UserApp>> getAllUserApps({int limit = 50});
  Future<List<UserApp>> searchUserApps(String query, {int limit = 20});
  Future<List<UserApp>> getUserAppsByIds(List<String> userIds);
}
