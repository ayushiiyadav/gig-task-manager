
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth firebaseAuth;

  FirebaseAuthRepository(this.firebaseAuth);

  AppUser? _mapUser(User? user) {
    if (user == null) return null;

    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
    );
  }

 @override
Future<AppUser?> signUp({
  required String name,
  required String email,
  required String password,
}) async {
  final credential = await firebaseAuth.createUserWithEmailAndPassword(
    email: email,
    password: password,
  );

  try {
    await credential.user?.updateDisplayName(name);
  } on FirebaseAuthException {
    // Account ban chuka hai, sirf naam save nahi hua
  }

  return _mapUser(credential.user);
}

@override
Stream<String?> get userName =>
    firebaseAuth.userChanges().map((user) => user?.displayName);
  @override
  Future<AppUser?> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    return _mapUser(credential.user);
  }

  @override
  Future<void> resetPassword({
    required String email,
  }) async {
    await firebaseAuth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> signOut() async {
    await firebaseAuth.signOut();
  }

  @override
  Stream<AppUser?> get authStateChanges {
    return firebaseAuth.authStateChanges().map(_mapUser);
  }
}
