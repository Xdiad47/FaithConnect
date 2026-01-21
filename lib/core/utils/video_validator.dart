import 'dart:io';
import 'package:video_compress/video_compress.dart';
import 'package:flutter_video_info/flutter_video_info.dart';

class VideoValidationResult {
  final bool isValid;
  final String? errorMessage;
  final Duration? duration;
  final double? fileSizeMB;
  final int? width;
  final int? height;
  final bool? isPortrait;

  VideoValidationResult({
    required this.isValid,
    this.errorMessage,
    this.duration,
    this.fileSizeMB,
    this.width,
    this.height,
    this.isPortrait,
  });
}

class VideoValidator {
  static const int maxDurationSeconds = 60;
  static const double maxFileSizeMB = 100.0;

  // ✅ ACCEPTS ALL VIDEOS - Only checks duration and file size
  static Future<VideoValidationResult> validateReelVideo(File videoFile) async {
    try {
      // Get file size
      final fileSizeBytes = await videoFile.length();
      final fileSizeMB = fileSizeBytes / (1024 * 1024);

      // Check file size
      if (fileSizeMB > maxFileSizeMB) {
        return VideoValidationResult(
          isValid: false,
          errorMessage: 'Video file is too large (${fileSizeMB.toStringAsFixed(1)}MB). Maximum size is ${maxFileSizeMB.toInt()}MB.',
          fileSizeMB: fileSizeMB,
        );
      }

      // Get video info
      final videoInfo = FlutterVideoInfo();
      final info = await videoInfo.getVideoInfo(videoFile.path);

      if (info == null) {
        return VideoValidationResult(
          isValid: false,
          errorMessage: 'Unable to read video information. Please try another video.',
        );
      }

      final duration = Duration(milliseconds: info.duration?.toInt() ?? 0);
      final width = info.width ?? 0;
      final height = info.height ?? 0;

      // Check duration
      if (duration.inSeconds > maxDurationSeconds) {
        return VideoValidationResult(
          isValid: false,
          errorMessage: 'Video is too long (${duration.inSeconds}s). Maximum duration is ${maxDurationSeconds}s.',
          duration: duration,
          fileSizeMB: fileSizeMB,
          width: width,
          height: height,
        );
      }

      if (duration.inSeconds < 1) {
        return VideoValidationResult(
          isValid: false,
          errorMessage: 'Video is too short. Minimum duration is 1 second.',
          duration: duration,
          fileSizeMB: fileSizeMB,
        );
      }

      // ✅ NO ORIENTATION CHECK - Accept all videos!
      final isPortrait = height > width;

      // ✅ All validations passed - Accept ANY video!
      return VideoValidationResult(
        isValid: true,
        duration: duration,
        fileSizeMB: fileSizeMB,
        width: width,
        height: height,
        isPortrait: isPortrait,
      );
    } catch (e) {
      return VideoValidationResult(
        isValid: false,
        errorMessage: 'Error validating video: $e',
      );
    }
  }

  static String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  static String formatFileSize(double sizeMB) {
    if (sizeMB < 1) {
      return '${(sizeMB * 1024).toStringAsFixed(0)} KB';
    }
    return '${sizeMB.toStringAsFixed(1)} MB';
  }
}
