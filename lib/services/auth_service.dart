
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Тіркелу
  Future<User?> register({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    return credential.user;
  }

  // Жүйеге кіру
  Future<User?> login({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    return credential.user;
  }

  // Аккаунттан шығу
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Қазіргі пайдаланушы
  User? get currentUser => _auth.currentUser;

  // Авторизацияны бақылау
  Stream<User?> get authStateChanges {
    return _auth.authStateChanges();
  }
}