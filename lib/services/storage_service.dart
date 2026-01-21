import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart';
import 'cloudinary_service.dart';
import '../../core/utils/video_validator.dart';

class StorageService {
  final CloudinaryService _cloudinaryService = CloudinaryService();
  final ImagePicker _imagePicker = ImagePicker();

  // Pick image from gallery
  Future<File?> pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('Error picking image: $e');
      return null;
    }
  }

  // Pick image from camera
  Future<File?> pickImageFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('Error taking photo: $e');
      return null;
    }
  }

  // Pick video from gallery (NO duration limit - we validate later)
  Future<File?> pickVideoFromGallery() async {
    try {
      final XFile? video = await _imagePicker.pickVideo(
        source: ImageSource.gallery,
        // ✅ REMOVED maxDuration - we check it in validation
      );

      if (video != null) {
        return File(video.path);
      }
      return null;
    } catch (e) {
      print('Error picking video: $e');
      return null;
    }
  }

  // ✅ NEW: Record video from camera with 60s limit
  Future<File?> recordVideoFromCamera() async {
    try {
      final XFile? video = await _imagePicker.pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(seconds: 60),
      );

      if (video != null) {
        return File(video.path);
      }
      return null;
    } catch (e) {
      print('Error recording video: $e');
      return null;
    }
  }

  // Upload profile photo
  Future<String> uploadProfilePhoto(File imageFile) async {
    return await _cloudinaryService.uploadImage(
      imageFile,
      folder: 'profile_photos',
    );
  }

  // Upload post image
  Future<String> uploadPostImage(File imageFile) async {
    return await _cloudinaryService.uploadImage(
      imageFile,
      folder: 'post_images',
    );
  }

  // Upload reel video with progress
  Future<String> uploadReelVideoWithProgress(
      File videoFile, {
        required Function(double) onProgress,
        required Function(String) onStatusChange,
      }) async {
    return await _cloudinaryService.uploadVideoWithProgress(
      videoFile,
      onProgress: onProgress,
      onStatusChange: onStatusChange,
    );
  }

  // Legacy method
  Future<String> uploadReelVideo(File videoFile) async {
    return await _cloudinaryService.uploadVideo(videoFile);
  }
}
