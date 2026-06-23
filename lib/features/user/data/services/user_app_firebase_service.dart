import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_app_model.dart';

class UserFirestoreService {
  final CollectionReference _usersCollection = FirebaseFirestore.instance
      .collection('users');

  Future<void> setUser(UserAppModel userApp) async {
    await _usersCollection.doc(userApp.userId).set(userApp.toJson());
  }

  Future<UserAppModel?> getUser(String userAppId) async {
    final doc = await _usersCollection.doc(userAppId).get();
    if (!doc.exists) return null;
    return UserAppModel.fromJson(doc);
  }

  Future<void> updateUser(UserAppModel userApp) async {
    await _usersCollection
        .doc(userApp.userId)
        .set(userApp.toJson(), SetOptions(merge: true));
  }

  Future<void> deletUser(String userAppId) async {
    await _usersCollection.doc(userAppId).delete();
  }

  Stream<UserAppModel?> watchUser(String userAppId) {
    return _usersCollection.doc(userAppId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserAppModel.fromJson(doc);
    });
  }

  Future<List<UserAppModel>> getAllUsers({int limit = 50}) async {
    final snapshot = await _usersCollection
        .orderBy('displayName')
        .limit(limit)
        .get();
    return snapshot.docs.map((doc) => UserAppModel.fromJson(doc)).toList();
  }

  //  Recherche par displayName (insensible à la casse - nécessite un index Firestore)
  Future<List<UserAppModel>> searchUsers(String query, {int limit = 20}) async {
    // Firestore ne supporte pas la recherche full-text nativement.
    // Solution simple : utiliser startAt/endAt sur un champ en minuscules.
    final searchLower = query.toLowerCase();
    final endLower = '$searchLower\uf8ff'; // caractère de fin Unicode
    final snapshot = await _usersCollection
        .where('displayNameLower', isGreaterThanOrEqualTo: searchLower)
        .where('displayNameLower', isLessThanOrEqualTo: endLower)
        .limit(limit)
        .get();
    return snapshot.docs.map((doc) => UserAppModel.fromJson(doc)).toList();
  }

  Future<List<UserAppModel>> getUsersByIds(List<String> userIds) async {
    if (userIds.isEmpty) return [];
    // Firestore "in" query limite à 10 valeurs, donc on peut découper.
    final batches = <List<UserAppModel>>[];
    for (var i = 0; i < userIds.length; i += 10) {
      final chunk = userIds.sublist(
        i,
        i + 10 > userIds.length ? userIds.length : i + 10,
      );
      final snapshot = await _usersCollection
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      batches.add(
        snapshot.docs.map((doc) => UserAppModel.fromJson(doc)).toList(),
      );
    }
    return batches.expand((i) => i).toList();
  }
}
