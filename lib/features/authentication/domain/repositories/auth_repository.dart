
import '../entities/app_user.dart';

abstract class AuthRepository {
  Future<AppUser?> signUp({
    required String email,
    required String password,
  });

  Future<AppUser?> signIn({
    required String email,
    required String password,
  });

  Future<void> resetPassword({
    required String email,
  });

  Future<void> signOut();

  Stream<AppUser?> get authStateChanges;
}
