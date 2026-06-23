import '../entities/auth_user.dart';

abstract class AuthRepository {
  //creation de l'interface AuthRepository avec
  //les méthodes signIn, signUp , signOut , singninWithGoogle et getCurrentUser
  Future<AuthUser?> signInWithGoogle();
  Future<void> signOut();
  Future<AuthUser?> currentUser();
  Future<AuthUser?> updateUserRole(String role);
}
