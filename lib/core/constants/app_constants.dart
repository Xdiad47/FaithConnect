class AppConstants {
  // App Info
  static const String appName = 'FaithConnect';
  static const String appVersion = '1.0.0';

  // Cloudinary Configuration (from your screenshot)
  //static const String cloudinaryCloudName = 'dc8btzgev';  // ✅ Your cloud name
  static const String cloudinaryCloudName = 'dx5ibzgwv';  // ✅ Your cloud name
  static const String cloudinaryUploadPreset = 'faithconnect_preset';  // The preset you created

  // Pagination
  static const int postsPerPage = 10;
  static const int reelsPerPage = 10;
  static const int messagesPerPage = 50;

  // Validation
  static const int minPasswordLength = 6;
  static const int maxBioLength = 150;
  static const int maxCaptionLength = 500;
  static const int minNameLength = 2;

  // Media
  static const int maxImageSizeMB = 5;  // 5MB max for images
  static const int maxVideoSizeMB = 50;  // 50MB max for videos
  static const int maxVideoDurationSeconds = 60;  // 60 seconds max for reels

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration uploadTimeout = Duration(minutes: 2);
}
