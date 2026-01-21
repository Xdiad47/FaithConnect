import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/video_validator.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/reel_viewmodel.dart';

class CreateReelScreen extends StatefulWidget {
  const CreateReelScreen({super.key});

  @override
  State<CreateReelScreen> createState() => _CreateReelScreenState();
}

class _CreateReelScreenState extends State<CreateReelScreen> {
  final _captionController = TextEditingController();
  late ReelViewModel _reelViewModel;
  VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    _reelViewModel = ReelViewModel();
  }

  @override
  void dispose() {
    _captionController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _pickVideo() async {
    await _reelViewModel.pickVideo();

    if (_reelViewModel.selectedVideo != null) {
      _initializeVideoPlayer(_reelViewModel.selectedVideo!);
    } else if (_reelViewModel.errorMessage != null) {
      // Show validation error
      _showErrorDialog(_reelViewModel.errorMessage!);
    }
  }

  void _initializeVideoPlayer(File videoFile) {
    _videoController?.dispose();
    _videoController = VideoPlayerController.file(videoFile)
      ..initialize().then((_) {
        setState(() {});
        _videoController?.play();
        _videoController?.setLooping(true);
      });
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error_outline, color: AppColors.error),
            SizedBox(width: 8),
            Text('Invalid Video'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }


  Future<void> _handleCreateReel() async {
    if (_reelViewModel.selectedVideo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a video'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final authViewModel = context.read<AuthViewModel>();
    final currentUser = authViewModel.currentUser;

    if (currentUser == null) return;

    final success = await _reelViewModel.createReel(
      leader: currentUser,
      videoFile: _reelViewModel.selectedVideo!,
      caption: _captionController.text,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reel uploaded successfully! 🎉'),
          backgroundColor: AppColors.success,
          duration: Duration(seconds: 2),
        ),
      );

      // ✅ IMPORTANT: Pop and refresh
      Navigator.pop(context, true); // Pass true to indicate success
    } else if (mounted && _reelViewModel.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_reelViewModel.errorMessage!),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }



  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _reelViewModel,
      child: Scaffold(
        backgroundColor: AppColors.black,
        appBar: AppBar(
          backgroundColor: AppColors.black,
          foregroundColor: AppColors.white,
          title: const Text(
            'Create Reel',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            Consumer<ReelViewModel>(
              builder: (context, viewModel, _) {
                return TextButton(
                  onPressed: viewModel.isUploading ? null : _handleCreateReel,
                  child: viewModel.isUploading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.white,
                    ),
                  )
                      : const Text(
                    'Post',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        body: Consumer<ReelViewModel>(
          builder: (context, viewModel, _) {
            // Show upload progress overlay
            if (viewModel.isUploading) {
              return _buildUploadingOverlay(viewModel);
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  // Video Preview or Picker
                  if (viewModel.selectedVideo == null)
                    _buildVideoPicker()
                  else
                    _buildVideoPreview(),

                  // Video Info (after valid selection)
                  if (viewModel.validationResult != null &&
                      viewModel.validationResult!.isValid)
                    _buildVideoInfo(viewModel.validationResult!),

                  // Caption Input
                  Container(
                    color: AppColors.white,
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Add Caption',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _captionController,
                          maxLines: 3,
                          maxLength: 150,
                          decoration: const InputDecoration(
                            hintText: 'Add a caption to your reel...',
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: AppColors.cardBackground,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Tips Section
                  _buildTipsSection(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Upload Progress Overlay
  Widget _buildUploadingOverlay(ReelViewModel viewModel) {
    final progressPercent = (viewModel.uploadProgress * 100).toInt();

    return Container(
      color: AppColors.black,
      child: Center(
        child: Container(
          margin: EdgeInsets.all(32),
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ✅ FIXED: Better aligned circular progress
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 100,
                    height: 100,
                    child: CircularProgressIndicator(
                      value: viewModel.uploadProgress,
                      strokeWidth: 8,
                      backgroundColor: AppColors.cardBackground,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  ),
                  Text(
                    '$progressPercent%',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 24),

              // Status Text
              Text(
                viewModel.uploadStatus,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              SizedBox(height: 8),

              Text(
                'Please wait, this may take a moment',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),

              SizedBox(height: 24),

              // Linear Progress Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: viewModel.uploadProgress,
                  minHeight: 8,
                  backgroundColor: AppColors.cardBackground,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),

              SizedBox(height: 16),

              // Cancel Button
              if (progressPercent < 95)
                TextButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text('Cancel Upload?'),
                        content: Text('Are you sure you want to cancel?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('No'),
                          ),
                          TextButton(
                            onPressed: () {
                              _reelViewModel.cancelUpload();
                              Navigator.pop(context);
                              Navigator.pop(context);
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.error,
                            ),
                            child: Text('Yes, Cancel'),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: Icon(Icons.close, size: 18),
                  label: Text('Cancel Upload'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.error,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }



  // Video Info Card
  Widget _buildVideoInfo(VideoValidationResult result) {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.success.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.success.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.success, size: 20),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Video Ready to Upload',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '${result.width}x${result.height} • ${VideoValidator.formatDuration(result.duration!)} • ${VideoValidator.formatFileSize(result.fileSizeMB!)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildVideoPicker() {
    final screenHeight = MediaQuery.of(context).size.height;
    final pickerHeight = screenHeight * 0.6;

    return Container(
      height: pickerHeight,
      color: AppColors.cardBackground,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.videocam,
              size: 64,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Create Your Reel',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'Record or choose a video in any orientation',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),

          const SizedBox(height: 32),

          // ✅ TWO BUTTONS: Camera and Gallery
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Record Video Button
              ElevatedButton.icon(
                onPressed: () async {
                  await _reelViewModel.recordVideo();
                  if (_reelViewModel.selectedVideo != null) {
                    _initializeVideoPlayer(_reelViewModel.selectedVideo!);
                  } else if (_reelViewModel.errorMessage != null) {
                    _showErrorDialog(_reelViewModel.errorMessage!);
                  }
                },
                icon: const Icon(Icons.videocam, size: 24),
                label: const Text(
                  'Record',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // Choose from Gallery Button
              ElevatedButton.icon(
                onPressed: _pickVideo,
                icon: const Icon(Icons.video_library, size: 24),
                label: const Text(
                  'Gallery',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  side: BorderSide(color: AppColors.primary, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }



  Widget _buildVideoPreview() {
    final screenHeight = MediaQuery.of(context).size.height;
    final previewHeight = screenHeight * 0.6;

    if (_videoController == null || !_videoController!.value.isInitialized) {
      return Container(
        height: previewHeight,
        color: AppColors.black,
        child: const Center(
          child: CircularProgressIndicator(color: AppColors.white),
        ),
      );
    }

    return Stack(
      children: [
        Container(
          height: previewHeight,
          color: AppColors.black,
          child: Center(
            child: AspectRatio(
              aspectRatio: _videoController!.value.aspectRatio,
              child: VideoPlayer(_videoController!),
            ),
          ),
        ),
        Positioned(
          top: 16,
          right: 16,
          child: Row(
            children: [
              // Play/Pause Button
              _buildControlButton(
                icon: _videoController!.value.isPlaying
                    ? Icons.pause
                    : Icons.play_arrow,
                onPressed: () {
                  setState(() {
                    if (_videoController!.value.isPlaying) {
                      _videoController!.pause();
                    } else {
                      _videoController!.play();
                    }
                  });
                },
              ),
              const SizedBox(width: 8),
              // Remove Button
              _buildControlButton(
                icon: Icons.close,
                onPressed: () {
                  setState(() {
                    _videoController?.dispose();
                    _videoController = null;
                    _reelViewModel.removeVideo();
                  });
                },
              ),
            ],
          ),
        ),
        // Video Duration
        Positioned(
          bottom: 16,
          left: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${_videoController!.value.position.inSeconds}s / ${_videoController!.value.duration.inSeconds}s',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black54,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildTipsSection() {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.info.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: AppColors.info,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Tips for great reels',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildTipItem('Record in any orientation you prefer'),
            _buildTipItem('Keep videos under 60 seconds'),
            _buildTipItem('Maximum file size: 100MB'),
            _buildTipItem('Share inspiring moments'),
          ],
        ),
      ),
    );
  }


  Widget _buildTipItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle,
            size: 16,
            color: AppColors.success,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
