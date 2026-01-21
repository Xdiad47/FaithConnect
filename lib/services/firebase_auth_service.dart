import 'package:firebase_auth/firebase_auth.dart';
// ✅ Removed google_sign_in import

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // ✅ Removed GoogleSignIn field

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Email/Password Sign Up
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Email/Password Sign In
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ✅ Google Sign In - REMOVED COMPLETELY
  // Will add back after fixing package issue

  // Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
    // ✅ Removed Google sign out
  }

  // Send Password Reset Email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Delete Account
  Future<void> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Handle Auth Exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password is too weak.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled.';
      default:
        return 'Authentication error: ${e.message}';
    }
  }
}
























// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
//
// class FirebaseAuthService {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   GoogleSignIn? _googleSignIn; // ✅ Make it nullable
//
//   // Get current user
//   User? get currentUser => _auth.currentUser;
//
//   // Auth state changes stream
//   Stream<User?> get authStateChanges => _auth.authStateChanges();
//
//   // Email/Password Sign Up
//   Future<UserCredential> signUpWithEmail({
//     required String email,
//     required String password,
//   }) async {
//     try {
//       return await _auth.createUserWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
//     } on FirebaseAuthException catch (e) {
//       throw _handleAuthException(e);
//     }
//   }
//
//   // Email/Password Sign In
//   Future<UserCredential> signInWithEmail({
//     required String email,
//     required String password,
//   }) async {
//     try {
//       return await _auth.signInWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
//     } on FirebaseAuthException catch (e) {
//       throw _handleAuthException(e);
//     }
//   }
//
//   // Google Sign In - WITH LAZY LOADING
//   Future<UserCredential?> signInWithGoogle() async {
//     try {
//       // ✅ Initialize GoogleSignIn ONLY when needed
//       _googleSignIn ??= GoogleSignIn();
//
//       // Sign out first to ensure clean state
//       await _googleSignIn!.signOut();
//
//       // Trigger the Google Sign In flow
//       final GoogleSignInAccount? googleUser = await _googleSignIn!.signIn();
//
//       if (googleUser == null) {
//         // User cancelled the sign-in
//         return null;
//       }
//
//       // Obtain the auth details
//       final GoogleSignInAuthentication googleAuth =
//       await googleUser.authentication;
//
//       // Create credential
//       final credential = GoogleAuthProvider.credential(
//         accessToken: googleAuth.accessToken,
//         idToken: googleAuth.idToken,
//       );
//
//       // Sign in to Firebase with credential
//       return await _auth.signInWithCredential(credential);
//     } catch (e) {
//       print('Google Sign In Error: $e');
//       throw Exception('Failed to sign in with Google: $e');
//     }
//   }
//
//   // Sign Out
//   Future<void> signOut() async {
//     final futures = <Future>[];
//
//     futures.add(_auth.signOut());
//
//     // Only sign out from Google if it was initialized
//     if (_googleSignIn != null) {
//       futures.add(_googleSignIn!.signOut());
//     }
//
//     await Future.wait(futures);
//   }
//
//   // Send Password Reset Email
//   Future<void> sendPasswordResetEmail(String email) async {
//     try {
//       await _auth.sendPasswordResetEmail(email: email);
//     } on FirebaseAuthException catch (e) {
//       throw _handleAuthException(e);
//     }
//   }
//
//   // Delete Account
//   Future<void> deleteAccount() async {
//     try {
//       await _auth.currentUser?.delete();
//     } on FirebaseAuthException catch (e) {
//       throw _handleAuthException(e);
//     }
//   }
//
//   // Handle Auth Exceptions
//   String _handleAuthException(FirebaseAuthException e) {
//     switch (e.code) {
//       case 'weak-password':
//         return 'The password is too weak.';
//       case 'email-already-in-use':
//         return 'An account already exists with this email.';
//       case 'user-not-found':
//         return 'No account found with this email.';
//       case 'wrong-password':
//         return 'Incorrect password.';
//       case 'invalid-email':
//         return 'Invalid email address.';
//       case 'user-disabled':
//         return 'This account has been disabled.';
//       case 'too-many-requests':
//         return 'Too many attempts. Please try again later.';
//       case 'operation-not-allowed':
//         return 'This sign-in method is not enabled.';
//       default:
//         return 'Authentication error: ${e.message}';
//     }
//   }
// }
