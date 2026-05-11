import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential?> signUp({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
    } on FirebaseAuthException catch (e) {
      throw _handleError(e);
    }
  }

  Future<UserCredential?> login({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
    } on FirebaseAuthException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> logout() async => await _auth.signOut();

  String _handleError(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':        return 'Password is too weak (min 6 chars).';
      case 'email-already-in-use': return 'An account already exists for this email.';
      case 'user-not-found':       return 'No user found for this email.';
      case 'wrong-password':       return 'Incorrect password. Try again.';
      case 'invalid-email':        return 'The email address is invalid.';
      case 'too-many-requests':    return 'Too many attempts. Try again later.';
      case 'network-request-failed': return 'Network error. Check your connection.';
      default: return e.message ?? 'An unexpected error occurred.';
    }
  }
}