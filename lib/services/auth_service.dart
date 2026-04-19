import "package:firebase_auth/firebase_auth.dart";

class AuthService {
  AuthService(this._auth);

  final FirebaseAuth _auth;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> register({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() => _auth.signOut();

  Future<String> idToken() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError("No authenticated user.");
    }
    final token = await user.getIdToken();
    if (token == null || token.isEmpty) {
      throw StateError("Could not obtain Firebase ID token.");
    }
    return token;
  }
}
