import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../services/firebase_auth_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthService firebaseAuthServices;

  AuthRepositoryImpl(this.firebaseAuthServices);

  @override
  Future<AuthUser?> signInWithGoogle() async {
    return await firebaseAuthServices.signInWithGoogle();
  }

  @override
  Future<AuthUser?> updateUserRole(String role) =>
      firebaseAuthServices.updateUserRole(role);
  @override
  Future<void> signOut() async {
    await firebaseAuthServices.signOut();
  }

  @override
  Future<AuthUser?> currentUser() async {
    await firebaseAuthServices.currentUser();
    return null;
  }
}
