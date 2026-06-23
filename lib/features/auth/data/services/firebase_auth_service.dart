import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:lelohub/features/auth/data/models/auth_user_model.dart';

class FirebaseAuthService {
  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final collection = FirebaseFirestore.instance.collection("users");
  final GoogleSignIn googleSignIn = GoogleSignIn();
  Future<AuthUserModel?> currentUser() async {
    final firebaseUser = firebaseAuth.currentUser;
    if (firebaseUser == null) return null;

    return getOrCreateUser(firebaseUser as AuthUserModel);
  }

  Future<AuthUserModel> getOrCreateUser(AuthUserModel firebaseUser) async {
    final docRef = collection.doc(firebaseUser.userId);
    final doc = await docRef.get();

    if (doc.exists && doc.data() != null) {
      return AuthUserModel.fromJson(firebaseUser.userId, doc.data()!);
    }
    final newUser = AuthUserModel(
      userId: firebaseUser.userId,
      name: firebaseUser.name,
      email: firebaseUser.email,
      role: 'visitor',
      imageUrl: firebaseUser.imageUrl,
    );

    await docRef.set(newUser.toJson());
    return newUser;
  }

  Future<AuthUserModel?> updateUserRole(String role) async {
    final firebaseUser = firebaseAuth.currentUser;
    if (firebaseUser == null) return null;

    final docRef = collection.doc(firebaseUser.uid);
    final existing = await docRef.get();
    final current = existing.data() ?? <String, dynamic>{};

    final updatedUser = AuthUserModel(
      userId: firebaseUser.uid,
      name: current['name'] ?? firebaseUser.displayName ?? 'visitor',
      email: current['email'] ?? firebaseUser.email ?? '',
      role: role,
      imageUrl: current['imageUrl'] ?? firebaseUser.photoURL,
    );

    await docRef.set(updatedUser.toJson());
    return updatedUser;
  }

  // GOOGLE SIGN IN
  Future<AuthUserModel?> signInWithGoogle() async {
    UserCredential result;

    if (kIsWeb) {
      // Web
      final googleProvider = GoogleAuthProvider();

      result = await firebaseAuth.signInWithPopup(googleProvider);
    } else {
      // Android / iOS
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) return null;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      result = await firebaseAuth.signInWithCredential(credential);
    }

    final firebaseUser = result.user;
    if (firebaseUser == null) return null;

    return getOrCreateUser(firebaseUser as AuthUserModel);
  }

  // SIGN OUT
  Future<void> signOut() async {
    try {
      await firebaseAuth.signOut();
      await googleSignIn.signOut();
    } catch (e) {
      throw Exception("Failed to logOut : $e");
    }
  }
}
