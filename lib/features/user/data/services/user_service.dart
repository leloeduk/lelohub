import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _database = FirebaseFirestore.instance;

  /// Retourne un flux de tous les utilisateurs.
  Stream<List<UserModel>> streamUsers() {
    return _database.collection('users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return UserModel.fromJson(doc.data());
      }).toList();
    });
  }

  Future<void> updateUser(UserModel user, String currentUserId) async {
    // SÉCURITÉ : Vérifier que l'utilisateur modifie uniquement ses propres données
    if (user.uid != currentUserId) {
      throw Exception(
        'Accès refusé : vous ne pouvez modifier que votre profil',
      );
    }
    await _database.collection('users').doc(user.uid).update(user.toJson());
  }

  Future<String> uploadUserImage(String uid, File imageFile) async {
    final storageRef = FirebaseStorage.instance.ref().child(
      'users/$uid/profile.jpg',
    );
    final uploadTask = storageRef.putFile(imageFile);
    final snapshot = await uploadTask.whenComplete(() {});
    final imageUrl = await snapshot.ref.getDownloadURL();

    await _database.collection('users').doc(uid).update({'imageUrl': imageUrl});
    return imageUrl;
  }

  Future<void> deleteUser(String uid, String currentUserId) async {
    // SÉCURITÉ : Vérifier que l'utilisateur supprime uniquement son propre compte
    if (uid != currentUserId) {
      throw Exception(
        'Accès refusé : vous ne pouvez supprimer que votre compte',
      );
    }

    final storageRef = FirebaseStorage.instance.ref().child(
      'users/$uid/profile.jpg',
    );
    try {
      await storageRef.delete();
    } on FirebaseException catch (error) {
      if (error.code != 'object-not-found') {
        rethrow;
      }
    }

    await _database.collection('users').doc(uid).delete();
  }
}
