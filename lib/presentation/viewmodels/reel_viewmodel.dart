import 'package:flutter/material.dart';
import 'dart:io';
import '../../data/repositories/reel_repository.dart';
import '../../data/models/user_model.dart';
import '../../data/models/reel_model.dart';
import '../../core/utils/video_validator.dart';
import 'package:share_plus/share_plus.dart';
import '../../services/firestore_service.dart';


class ReelViewModel extends ChangeNotifier {
  final ReelRepository _reelRepository = ReelRepository();

  final FirestoreService _firestoreService = FirestoreService(); // ✅ NEW
  Set<String> _savedReelIds = {}; // ✅ NEW

  // ✅ NEW: Check if reel is saved
  bool isReelSaved(String reelId) => _savedReelIds.contains(reelId);


  List<ReelModel> _reels = [];
  bool _isLoading = false;
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String _uploadStatus = '';
  String? _errorMessage;
  File? _selectedVideo;
  VideoValidationResult? _validationResult;

  List<ReelModel> get reels => _reels;
  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  double get uploadProgress => _uploadProgress;
  String get uploadStatus => _uploadStatus;
  String? get errorMessage => _errorMessage;
  File? get selectedVideo => _selectedVideo;
  VideoValidationResult? get validationResult => _validationResult;


  // ✅ NEW: Initialize saved reels
  Future<void> initializeSavedReels(String userId) async {
    _firestoreService.getSavedReelsStream(userId).listen((savedIds) {  // ✅ CORRECT
      _savedReelIds = savedIds.toSet();
      notifyListeners();
    });
  }


// ✅ NEW: Share reel
  Future<void> shareReel(ReelModel reel) async {
    try {
      final text = '''
Check out this reel by ${reel.leaderName}!

${reel.caption ?? 'Amazing spiritual content!'}

Join FaithConnect to see more inspiring content from religious leaders.
''';

      await Share.share(
        text,
        subject: 'Reel by ${reel.leaderName}',
      );
    } catch (e) {
      _errorMessage = 'Error sharing: $e';
      notifyListeners();
    }
  }

// ✅ NEW: Toggle save reel
  Future<void> toggleSaveReel(String userId, String reelId) async {
    try {
      if (_savedReelIds.contains(reelId)) {
        await _firestoreService.unsaveReel(userId, reelId);
        _savedReelIds.remove(reelId);
      } else {
        await _firestoreService.saveReel(userId, reelId);
        _savedReelIds.add(reelId);
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error saving reel: $e';
      notifyListeners();
    }
  }



  // Pick video from gallery and validate
  Future<void> pickVideo() async {
    try {
      _errorMessage = null;
      notifyListeners();

      final video = await _reelRepository.pickReelVideo();
      if (video != null) {
        await _validateAndSetVideo(video);
      }
    } catch (e) {
      _errorMessage = 'Error picking video: $e';
      _selectedVideo = null;
      notifyListeners();
    }
  }

  // ✅ NEW: Record video with camera and validate
  Future<void> recordVideo() async {
    try {
      _errorMessage = null;
      notifyListeners();

      final video = await _reelRepository.recordReelVideo();
      if (video != null) {
        await _validateAndSetVideo(video);
      }
    } catch (e) {
      _errorMessage = 'Error recording video: $e';
      _selectedVideo = null;
      notifyListeners();
    }
  }

  // ✅ Common validation method
  Future<void> _validateAndSetVideo(File video) async {
    _validationResult = await VideoValidator.validateReelVideo(video);

    if (_validationResult!.isValid) {
      _selectedVideo = video;
    } else {
      _errorMessage = _validationResult!.errorMessage;
      _selectedVideo = null;
    }
    notifyListeners();
  }

  // Remove selected video
  void removeVideo() {
    _selectedVideo = null;
    _validationResult = null;
    _errorMessage = null;
    notifyListeners();
  }

  // Create reel with progress tracking
  Future<bool> createReel({
    required UserModel leader,
    required File videoFile,
    String? caption,
  }) async {
    _isUploading = true;
    _uploadProgress = 0.0;
    _uploadStatus = 'Starting upload...';
    _errorMessage = null;
    notifyListeners();

    try {
      await _reelRepository.createReelWithProgress(
        leader: leader,
        videoFile: videoFile,
        caption: caption?.trim(),
        onProgress: (progress) {
          _uploadProgress = progress;
          notifyListeners();
        },
        onStatusChange: (status) {
          _uploadStatus = status;
          notifyListeners();
        },
      );

      _isUploading = false;
      _uploadProgress = 1.0;
      _uploadStatus = 'Upload complete!';
      _selectedVideo = null;
      _validationResult = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isUploading = false;
      _uploadProgress = 0.0;
      _uploadStatus = '';
      notifyListeners();
      return false;
    }
  }

  // Cancel upload
  void cancelUpload() {
    _isUploading = false;
    _uploadProgress = 0.0;
    _uploadStatus = 'Upload cancelled';
    notifyListeners();
  }

  // Listen to reels stream
  void listenToReels() {
    print('═══════════════════════════════════════');
    print('🎥 VIEWMODEL: Starting to listen to ALL reels...');
    print('═══════════════════════════════════════');

    _reelRepository.getReelsStream(limit: 10).listen(
          (reels) {
        print('🎥 VIEWMODEL: Received ${reels.length} reels from stream');
        _reels = reels;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        print('❌ VIEWMODEL ERROR: $error');
        _isLoading = false;
        notifyListeners();
      },
    );
  }

// ✅ NEW: Listen to specific leader's reels
  void listenToLeaderReels(String leaderId) {
    print('═══════════════════════════════════════');
    print('🎥 VIEWMODEL: Starting to listen to LEADER reels...');
    print('   Leader ID: $leaderId');
    print('═══════════════════════════════════════');

    _isLoading = true;
    notifyListeners();

    _reelRepository.getLeaderReelsStream(leaderId).listen(
          (reels) {
        print('🎥 VIEWMODEL: Received ${reels.length} reels for leader $leaderId');
        _reels = reels;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        print('❌ VIEWMODEL ERROR: $error');
        _isLoading = false;
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }


  // Toggle like with notification
  Future<void> toggleLike(String reelId, String userId, String userName) async {
    try {
      await _reelRepository.toggleLikeWithNotification(reelId, userId, userName);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }


  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
