import 'package:flutter/material.dart';
import 'dart:io';
import '../../data/repositories/post_repository.dart';
import '../../data/models/user_model.dart';

class PostViewModel extends ChangeNotifier {
  final PostRepository _postRepository = PostRepository();

  bool _isLoading = false;
  bool _isUploading = false;
  String? _errorMessage;
  File? _selectedImage;

  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  String? get errorMessage => _errorMessage;
  File? get selectedImage => _selectedImage;

  // Pick image
  Future<void> pickImage() async {
    try {
      final image = await _postRepository.pickPostImage();
      if (image != null) {
        _selectedImage = image;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Remove selected image
  void removeImage() {
    _selectedImage = null;
    notifyListeners();
  }

  // Create post
  Future<bool> createPost({
    required UserModel leader,
    required String caption,
  }) async {
    if (caption.trim().isEmpty && _selectedImage == null) {
      _errorMessage = 'Please add a caption or image';
      notifyListeners();
      return false;
    }

    _isUploading = true;
    notifyListeners();

    try {
      await _postRepository.createPost(
        leader: leader,
        caption: caption.trim(),
        imageFile: _selectedImage,
      );

      _isUploading = false;
      _selectedImage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isUploading = false;
      notifyListeners();
      return false;
    }
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
