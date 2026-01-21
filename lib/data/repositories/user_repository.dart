
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';
import '../models/user_model.dart';
import 'dart:io';

class UserRepository {
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();

  // Get user by ID
  Future<UserModel?> getUser(String userId) async {
    return await _firestoreService.getUser(userId);
  }

  // Get user stream
  Stream<UserModel?> getUserStream(String userId) {
    return _firestoreService.getUserStream(userId);
  }

  // Update user profile
  Future<void> updateProfile({
    required String userId,
    String? name,
    String? bio,
    File? photoFile,
  }) async {
    final Map<String, dynamic> updates = {};

    if (name != null) updates['name'] = name;
    if (bio != null) updates['bio'] = bio;

    // Upload photo if provided
    if (photoFile != null) {
      final photoUrl = await _storageService.uploadProfilePhoto(photoFile);
      updates['photoUrl'] = photoUrl;
    }

    if (updates.isNotEmpty) {
      await _firestoreService.updateUser(userId, updates);
    }
  }

  // Get all leaders
  Future<List<UserModel>> getLeaders() async {
    return await _firestoreService.getLeaders();
  }

  // Get followers
  Future<List<UserModel>> getFollowers(String leaderId) async {
    return await _firestoreService.getFollowers(leaderId);
  }

  // Pick profile photo
  Future<File?> pickProfilePhoto() async {
    return await _storageService.pickImageFromGallery();
  }
}
