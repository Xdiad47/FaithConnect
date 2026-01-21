import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:video_compress/video_compress.dart';
import 'dart:io';

class CloudinaryService {
  static const String cloudName = 'dx5ibzgwv';
  static const String uploadPreset = 'faithconnect_unsigned';

  final CloudinaryPublic cloudinary = CloudinaryPublic(
    cloudName,
    uploadPreset,
    cache: false,
  );

  // Upload image
  Future<String> uploadImage(File imageFile, {String folder = 'images'}) async {
    try {
      print('📤 Uploading image to Cloudinary...');

      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          folder: 'faithconnect/$folder',
          resourceType: CloudinaryResourceType.Image,
        ),
      );

      print('✅ Image uploaded: ${response.secureUrl}');
      return response.secureUrl;
    } catch (e) {
      print('❌ Image upload failed: $e');
      throw Exception('Failed to upload image: $e');
    }
  }

  // Upload video with compression and progress tracking
  Future<String> uploadVideoWithProgress(
      File videoFile, {
        required Function(double) onProgress,
        required Function(String) onStatusChange,
      }) async {
    try {
      // Step 1: Compress video (0% - 50%)
      onStatusChange('Compressing video...');
      onProgress(0.1);

      final compressedVideo = await _compressVideo(videoFile, (progress) {
        // Map compression progress to 0-50%
        onProgress(progress * 0.5);
      });

      onProgress(0.5);
      onStatusChange('Uploading to cloud...');

      // Step 2: Upload compressed video (50% - 100%)
      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          compressedVideo.path,
          folder: 'faithconnect/reels',
          resourceType: CloudinaryResourceType.Video,
        ),
      );

      // Simulate upload progress (cloudinary_public doesn't support progress)
      onProgress(0.7);
      await Future.delayed(Duration(milliseconds: 500));
      onProgress(0.9);
      await Future.delayed(Duration(milliseconds: 500));
      onProgress(1.0);

      onStatusChange('Upload complete!');

      // Clean up compressed file
      try {
        await compressedVideo.delete();
      } catch (e) {
        print('Could not delete compressed file: $e');
      }

      print('✅ Video uploaded: ${response.secureUrl}');
      return response.secureUrl;
    } catch (e) {
      print('❌ Video upload failed: $e');
      throw Exception('Failed to upload video: $e');
    }
  }

  // Compress video
  Future<File> _compressVideo(File videoFile, Function(double) onProgress) async {
    try {
      VideoCompress.compressProgress$.subscribe((progress) {
        onProgress(progress / 100);
      });

      final info = await VideoCompress.compressVideo(
        videoFile.path,
        quality: VideoQuality.MediumQuality,
        deleteOrigin: false,
        includeAudio: true,
        // ✅ ADD THESE SETTINGS:
        frameRate: 30, // Limit to 30fps
      );

      if (info == null || info.file == null) {
        throw Exception('Video compression failed');
      }

      print('✅ Video compressed: ${info.file!.path}');
      print('📊 Original: ${(videoFile.lengthSync() / (1024 * 1024)).toStringAsFixed(1)}MB');
      print('📊 Compressed: ${(info.filesize! / (1024 * 1024)).toStringAsFixed(1)}MB');

      return info.file!;
    } catch (e) {
      print('❌ Video compression failed: $e');
      throw Exception('Failed to compress video: $e');
    }
  }


  // Legacy method (for backward compatibility)
  Future<String> uploadVideo(File videoFile) async {
    return uploadVideoWithProgress(
      videoFile,
      onProgress: (progress) => print('Progress: ${(progress * 100).toInt()}%'),
      onStatusChange: (status) => print(status),
    );
  }
}
