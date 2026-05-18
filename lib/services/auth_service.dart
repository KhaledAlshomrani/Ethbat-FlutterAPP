// Import Firebase Authentication package
import "package:firebase_auth/firebase_auth.dart";

// Service responsible for authentication actions
class AuthService {

  // Constructor receives FirebaseAuth instance
  AuthService(this._auth);

  // FirebaseAuth object used to access Firebase authentication
  final FirebaseAuth _auth;

  // Stream that listens to login/logout changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Returns the currently logged-in user, or null if no user is logged in
  User? get currentUser => _auth.currentUser;

  // Signs in user using email and password
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {

    // Calls Firebase login method
    return _auth.signInWithEmailAndPassword(

      // Removes extra spaces from email
      email: email.trim(),

      // Sends password as entered
      password: password,
    );
  }

  // Registers a new user using email and password
  Future<UserCredential> register({
    required String email,
    required String password,
  }) {

    // Calls Firebase register method
    return _auth.createUserWithEmailAndPassword(

      // Removes extra spaces from email
      email: email.trim(),

      // Sends password as entered
      password: password,
    );
  }

  // Signs out the current user
  Future<void> signOut() => _auth.signOut();

  // Gets Firebase ID token for the current user
  Future<String> idToken() async {

    // Get current user
    final user = _auth.currentUser;

    // If no user is logged in, throw an error
    if (user == null) {
      throw StateError("No authenticated user.");
    }

    // Request Firebase ID token
    final token = await user.getIdToken();

    // If token is missing or empty, throw an error
    if (token == null || token.isEmpty) {
      throw StateError("Could not obtain Firebase ID token.");
    }

    // Return valid token
    return token;
  }
}
