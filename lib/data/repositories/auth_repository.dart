import '../../services/firebase_auth_service.dart';
import '../../services/firestore_service.dart';
import '../models/user_model.dart';
import '../../core/constants/enums.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final FirestoreService _firestoreService = FirestoreService();

  // Public getter for auth service (needed by ViewModel)
  FirebaseAuthService get authService => _authService;

  // Get current user ID
  String? get currentUserId => _authService.currentUser?.uid;

  // Auth state changes
  Stream<User?> get authStateChanges => _authService.authStateChanges;

  // Sign up with email
  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required UserRole role,
    Faith? faith,
    String? bio,
  }) async {
    try {
      // Create auth user
      final userCredential = await _authService.signUpWithEmail(
        email: email,
        password: password,
      );

      if (userCredential.user == null) {
        throw Exception('Failed to create user');
      }

      // Create user model
      final user = UserModel(
        id: userCredential.user!.uid,
        name: name,
        email: email,
        role: role,
        faith: faith,
        bio: bio,
        photoUrl: null,
        postsCount: 0,
        followersCount: 0,
        followingCount: 0,
        createdAt: DateTime.now(),
      );

      // Save to Firestore
      await _firestoreService.createUser(user);

      return user;
    } catch (e) {
      print('Sign up error: $e');
      rethrow;
    }
  }

  // Sign in with email
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _authService.signInWithEmail(
        email: email,
        password: password,
      );

      if (userCredential.user == null) {
        throw Exception('Failed to sign in');
      }

      // Get user data from Firestore
      final user = await _firestoreService.getUser(userCredential.user!.uid);

      if (user == null) {
        throw Exception('User data not found in database');
      }

      return user;
    } catch (e) {
      print('Sign in error: $e');
      rethrow;
    }
  }

  // ✅ Google Sign-In methods - REMOVED
  // Will add back after fixing package issue

  // Get current user data
  Future<UserModel?> getCurrentUser() async {
    try {
      final userId = currentUserId;
      if (userId == null) return null;

      return await _firestoreService.getUser(userId);
    } catch (e) {
      print('Get current user error: $e');
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _authService.signOut();
    } catch (e) {
      print('Sign out error: $e');
      rethrow;
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _authService.sendPasswordResetEmail(email);
    } catch (e) {
      print('Password reset error: $e');
      rethrow;
    }
  }

  // Delete account
  Future<void> deleteAccount() async {
    try {
      // Just delete from Firebase Auth
      // Firestore data will remain for record-keeping
      await _authService.deleteAccount();
    } catch (e) {
      print('Delete account error: $e');
      rethrow;
    }
  }
}









