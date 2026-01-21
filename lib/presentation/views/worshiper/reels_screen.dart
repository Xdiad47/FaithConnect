import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart'; // ✅ Add this to pubspec.yaml
import '../../../core/theme/app_colors.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/reel_viewmodel.dart';
import '../../viewmodels/leader_viewmodel.dart'; // ✅ NEW: For follow logic
import '../common/leader_profile_screen.dart';

class ReelsScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  const ReelsScreen({
    super.key,
    this.onBackToHome, // ✅ ADD THIS
  });

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  late ReelViewModel _reelViewModel;
  late LeaderViewModel _leaderViewModel; // ✅ NEW
  late PageController _pageController;
  String? _currentUserId;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _reelViewModel = ReelViewModel();
    _leaderViewModel = LeaderViewModel(); // ✅ NEW
    _pageController = PageController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeReels();
    });
  }

  Future<void> _initializeReels() async {
    final authViewModel = context.read<AuthViewModel>();
    _currentUserId = authViewModel.currentUser?.id;

    print('👤 Current User ID: $_currentUserId');
    print('🎥 Starting to listen to reels...');

    _reelViewModel.listenToReels();

    if (_currentUserId != null) {
      _reelViewModel.initializeSavedReels(_currentUserId!);
      await _leaderViewModel.loadLeaders(_currentUserId!); // ✅ NEW: Load leaders
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _reelViewModel),
        ChangeNotifierProvider.value(value: _leaderViewModel), // ✅ NEW
      ],
      child: Container(
        color: AppColors.black,
        child: Stack(
          children: [
            // ✅ Main Content
            Consumer<ReelViewModel>(
              builder: (context, viewModel, _) {
                if (viewModel.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.white),
                  );
                }

                if (viewModel.reels.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.play_circle_outline,
                          size: 80,
                          color: AppColors.white.withOpacity(0.5),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'No reels yet',
                          style: TextStyle(
                            fontSize: 20,
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Reels from religious leaders will appear here',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return PageView.builder(
                  controller: _pageController,
                  scrollDirection: Axis.vertical,
                  itemCount: viewModel.reels.length,
                  physics: const PageScrollPhysics(),
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final reel = viewModel.reels[index];
                    return ReelPlayerWidget(
                      key: ValueKey(reel.id),
                      reel: reel,
                      isActive: index == _currentIndex,
                      currentUserId: _currentUserId ?? '',
                      onLike: () {
                        if (_currentUserId != null) {
                          final currentUser = context.read<AuthViewModel>().currentUser;
                          if (currentUser != null) {
                            viewModel.toggleLike(
                              reel.id,
                              _currentUserId!,
                              currentUser.name,
                            );
                          }
                        }
                      },
                      onProfileTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LeaderProfileScreen(
                              leaderId: reel.leaderId,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),

            // ✅ AppBar Overlay
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // ✅ BACK BUTTON - Switches to Home tab
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: AppColors.white),
                        onPressed: () {
                          // Go back to home tab
                          widget.onBackToHome?.call();
                        },
                      ),
                      const Text(
                        'Reels',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                          fontSize: 20,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.camera_alt, color: AppColors.white),
                        onPressed: () {
                          Navigator.pushNamed(context, '/create-reel');
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),



          ],
        ),
      ),
    );
  }
}

// ✅ UPDATED Reel Player Widget
class ReelPlayerWidget extends StatefulWidget {
  final dynamic reel;
  final bool isActive;
  final String currentUserId;
  final VoidCallback onLike;
  final VoidCallback onProfileTap;

  const ReelPlayerWidget({
    super.key,
    required this.reel,
    required this.isActive,
    required this.currentUserId,
    required this.onLike,
    required this.onProfileTap,
  });

  @override
  State<ReelPlayerWidget> createState() => _ReelPlayerWidgetState();
}

class _ReelPlayerWidgetState extends State<ReelPlayerWidget> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isMuted = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.reel.videoUrl),
      );

      await _controller!.initialize();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });

        if (widget.isActive) {
          _controller!.play();
          _controller!.setLooping(true);
        }
      }
    } catch (e) {
      print('❌ Error initializing video: $e');
    }
  }

  @override
  void didUpdateWidget(ReelPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _controller?.play();
    } else if (!widget.isActive && oldWidget.isActive) {
      _controller?.pause();
      _controller?.seekTo(Duration.zero);
    }
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
      _controller?.setVolume(_isMuted ? 0 : 1);
    });
  }

  @override
  void dispose() {
    _controller?.pause();
    _controller?.dispose();
    super.dispose();
  }

  // ✅ Format count (1000 → 1K, 1000000 → 1M)
  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Container(
        color: AppColors.black,
        child: const Center(
          child: CircularProgressIndicator(color: AppColors.white),
        ),
      );
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return Container(
        color: AppColors.black,
        child: const Center(
          child: Text(
            'Video unavailable',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final isLiked = widget.reel.isLikedBy(widget.currentUserId);
    final screenSize = MediaQuery.of(context).size;

    return Stack(
      fit: StackFit.expand,
      children: [
        // ✅ Video Player - FULL SCREEN
        GestureDetector(
          onTap: () {
            if (_controller!.value.isPlaying) {
              _controller!.pause();
            } else {
              _controller!.play();
            }
          },
          child: Container(
            width: screenSize.width,
            height: screenSize.height,
            color: AppColors.black,
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller!.value.size.width,
                height: _controller!.value.size.height,
                child: VideoPlayer(_controller!),
              ),
            ),
          ),
        ),

        // ✅ Gradient Overlays
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 150,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.6),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 250,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withOpacity(0.8),
                  Colors.black.withOpacity(0.4),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // ✅ RIGHT SIDE ACTIONS (UPDATED)
        Positioned(
          right: 12,
          bottom: 120,
          child: Column(
            children: [
              // ✅ Like Button (Dynamic Count)
              _buildActionButton(
                icon: Icons.favorite,
                color: isLiked ? AppColors.likeRed : AppColors.white,
                label: _formatCount(widget.reel.likesCount),
                isFilled: isLiked,
                onTap: widget.onLike,
              ),
              const SizedBox(height: 24),

              // ✅ Comment Button (SVG + Dynamic Count)
              _buildSvgActionButton(
                svgPath: 'assets/icons/comment.svg',
                label: _formatCount(widget.reel.commentsCount),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Comments coming soon!')),
                  );
                },
              ),
              const SizedBox(height: 24),

              // ✅ Share Button (SVG Rotated 90°, NO Count)
              _buildSvgActionButton(
                svgPath: 'assets/icons/share.svg',
                label: '',
                rotation: 90,
                onTap: () {
                  context.read<ReelViewModel>().shareReel(widget.reel);
                },
              ),
              const SizedBox(height: 24),

              // ✅ THREE DOTS MENU (MOVED HERE - Aligned with other buttons)
              GestureDetector(
                onTap: () {
                  _showReelOptions(context);
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.more_horiz,
                    color: AppColors.white,
                    size: 28,
                  ),
                ),
              ),
            ],
          ),
        ),


        // ✅ BOTTOM LEFT INFO (UPDATED with Follow Button)
        // ✅ BOTTOM LEFT INFO (REMOVED Three Dots from here)
        Positioned(
          left: 16,
          right: 90,
          bottom: 100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✅ Leader Info Row
              Row(
                children: [
                  // Profile Photo
                  GestureDetector(
                    onTap: widget.onProfileTap,
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.cardBackground,
                      backgroundImage: widget.reel.leaderPhotoUrl != null
                          ? CachedNetworkImageProvider(
                        widget.reel.leaderPhotoUrl!,
                      )
                          : null,
                      child: widget.reel.leaderPhotoUrl == null
                          ? Text(
                        _getInitials(widget.reel.leaderName),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      )
                          : null,
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Name + Verification Badge
                  Expanded(
                    child: GestureDetector(
                      onTap: widget.onProfileTap,
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              widget.reel.leaderName,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                shadows: [
                                  Shadow(
                                    offset: Offset(0, 1),
                                    blurRadius: 3,
                                    color: Colors.black45,
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          // ✅ Verification Badge
                          Container(
                            width: 16,
                            height: 16,
                            decoration: const BoxDecoration(
                              color: Color(0xFF4CAF50),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // ✅ FOLLOW BUTTON (Dynamic)
                  Consumer<LeaderViewModel>(
                    builder: (context, leaderViewModel, _) {
                      final isFollowing = leaderViewModel.isFollowing(widget.reel.leaderId);

                      if (isFollowing) {
                        return const SizedBox.shrink();
                      }

                      return GestureDetector(
                        onTap: () {
                          if (widget.currentUserId.isNotEmpty) {
                            leaderViewModel.toggleFollow(
                              widget.currentUserId,
                              widget.reel.leaderId,
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            border: Border.all(
                              color: AppColors.white,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Follow',
                            style: TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ✅ Caption (NO Three Dots Here)
              if (widget.reel.caption != null && widget.reel.caption!.isNotEmpty)
                Text(
                  widget.reel.caption!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    height: 1.3,
                    shadows: [
                      Shadow(
                        offset: Offset(0, 1),
                        blurRadius: 3,
                        color: Colors.black45,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

      ],
    );
  }

  // ✅ Regular Icon Action Button
  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String label,
    bool isFilled = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),
          if (label.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
                shadows: [
                  Shadow(
                    offset: Offset(0, 1),
                    blurRadius: 3,
                    color: Colors.black45,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ✅ SVG Icon Action Button (with rotation support)
  Widget _buildSvgActionButton({
    required String svgPath,
    required String label,
    double rotation = 0,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Transform.rotate(
              angle: rotation * 3.14159 / 180, // Convert degrees to radians
              child: SvgPicture.asset(
                svgPath,
                width: 28,
                height: 28,
                colorFilter: const ColorFilter.mode(
                  AppColors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          if (label.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
                shadows: [
                  Shadow(
                    offset: Offset(0, 1),
                    blurRadius: 3,
                    color: Colors.black45,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ✅ Get initials from name
  String _getInitials(String name) {
    if (name.isEmpty) return '';

    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  // ✅ Show reel options menu
  void _showReelOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.report_outlined),
                title: const Text('Report'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Report feature coming soon!')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.block_outlined),
                title: const Text('Not interested'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Feature coming soon!')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}


















/*
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/reel_viewmodel.dart';
import '../common/leader_profile_screen.dart';

class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() {
    print('🎥🎥🎥 ReelsScreen: createState called');
    return _ReelsScreenState();
  }
}

class _ReelsScreenState extends State<ReelsScreen> {
  late ReelViewModel _reelViewModel;
  late PageController _pageController;
  String? _currentUserId;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _reelViewModel = ReelViewModel();
    _pageController = PageController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeReels();
    });
  }

  Future<void> _initializeReels() async {
    final authViewModel = context.read<AuthViewModel>();
    _currentUserId = authViewModel.currentUser?.id;

    print('👤 Current User ID: $_currentUserId');
    print('🎥 Starting to listen to reels...');

    _reelViewModel.listenToReels();

    if (_currentUserId != null) {
      _reelViewModel.initializeSavedReels(_currentUserId!);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _reelViewModel,
      child: Container(
        color: AppColors.black, // ✅ CHANGED: Container instead of Scaffold
        child: Stack(
          children: [
            // ✅ Main Content
            Consumer<ReelViewModel>(
              builder: (context, viewModel, _) {
                if (viewModel.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.white),
                  );
                }

                if (viewModel.reels.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.play_circle_outline,
                          size: 80,
                          color: AppColors.white.withOpacity(0.5),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'No reels yet',
                          style: TextStyle(
                            fontSize: 20,
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Reels from religious leaders will appear here',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return PageView.builder(
                  controller: _pageController,
                  scrollDirection: Axis.vertical,
                  itemCount: viewModel.reels.length,
                  physics: const PageScrollPhysics(),
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final reel = viewModel.reels[index];
                    return ReelPlayerWidget(
                      key: ValueKey(reel.id),
                      reel: reel,
                      isActive: index == _currentIndex,
                      currentUserId: _currentUserId ?? '',
                      onLike: () {
                        if (_currentUserId != null) {
                          final currentUser = context.read<AuthViewModel>().currentUser;
                          if (currentUser != null) {
                            viewModel.toggleLike(
                              reel.id,
                              _currentUserId!,
                              currentUser.name,
                            );
                          }
                        }
                      },
                      onProfileTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LeaderProfileScreen(
                              leaderId: reel.leaderId,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),

            // ✅ AppBar Overlay - Positioned on top
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 48), // Balance for camera icon
                      const Text(
                        'Reels',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                          fontSize: 20,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.camera_alt, color: AppColors.white),
                        onPressed: () {
                          Navigator.pushNamed(context, '/create-reel');
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Reel Player Widget - Full Screen Portrait
class ReelPlayerWidget extends StatefulWidget {
  final dynamic reel;
  final bool isActive;
  final String currentUserId;
  final VoidCallback onLike;
  final VoidCallback onProfileTap;

  const ReelPlayerWidget({
    super.key,
    required this.reel,
    required this.isActive,
    required this.currentUserId,
    required this.onLike,
    required this.onProfileTap,
  });

  @override
  State<ReelPlayerWidget> createState() => _ReelPlayerWidgetState();
}

class _ReelPlayerWidgetState extends State<ReelPlayerWidget> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isMuted = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.reel.videoUrl),
      );

      await _controller!.initialize();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });

        if (widget.isActive) {
          _controller!.play();
          _controller!.setLooping(true);
        }
      }
    } catch (e) {
      print('❌ Error initializing video: $e');
    }
  }

  @override
  void didUpdateWidget(ReelPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _controller?.play();
    } else if (!widget.isActive && oldWidget.isActive) {
      _controller?.pause();
      _controller?.seekTo(Duration.zero);
    }
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
      _controller?.setVolume(_isMuted ? 0 : 1);
    });
  }

  @override
  void dispose() {
    _controller?.pause();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Container(
        color: AppColors.black,
        child: const Center(
          child: CircularProgressIndicator(color: AppColors.white),
        ),
      );
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return Container(
        color: AppColors.black,
        child: const Center(
          child: Text(
            'Video unavailable',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final isLiked = widget.reel.isLikedBy(widget.currentUserId);
    final screenSize = MediaQuery.of(context).size;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Video Player - FULL SCREEN
        GestureDetector(
          onTap: () {
            if (_controller!.value.isPlaying) {
              _controller!.pause();
            } else {
              _controller!.play();
            }
          },
          child: Container(
            width: screenSize.width,
            height: screenSize.height,
            color: AppColors.black,
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller!.value.size.width,
                height: _controller!.value.size.height,
                child: VideoPlayer(_controller!),
              ),
            ),
          ),
        ),

        // Gradient Overlays
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 150,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.6),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 250,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: AppColors.reelOverlayGradient,
              ),
            ),
          ),
        ),

        // Side Actions
        Positioned(
          right: 12,
          bottom: 180,
          child: Column(
            children: [
              // Like Button
              _buildActionButton(
                icon: isLiked ? Icons.favorite : Icons.favorite_border,
                color: isLiked ? AppColors.likeRed : AppColors.white,
                label: widget.reel.likesCount > 0
                    ? '${widget.reel.likesCount}'
                    : '',
                onTap: widget.onLike,
              ),
              const SizedBox(height: 20),

              // Comment Button
              _buildActionButton(
                icon: Icons.chat_bubble_outline,
                color: AppColors.white,
                label: widget.reel.commentsCount > 0
                    ? '${widget.reel.commentsCount}'
                    : '',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Comments coming soon!')),
                  );
                },
              ),
              const SizedBox(height: 20),

              // Share Button
              _buildActionButton(
                icon: Icons.share,
                color: AppColors.white,
                label: '',
                onTap: () {
                  context.read<ReelViewModel>().shareReel(widget.reel);
                },
              ),
              const SizedBox(height: 20),

              // Save Button
              Consumer<ReelViewModel>(
                builder: (context, viewModel, _) {
                  final isSaved = viewModel.isReelSaved(widget.reel.id);
                  return _buildActionButton(
                    icon: isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color: isSaved ? AppColors.primary : AppColors.white,
                    label: '',
                    onTap: () {
                      if (widget.currentUserId.isNotEmpty) {
                        viewModel.toggleSaveReel(
                          widget.currentUserId,
                          widget.reel.id,
                        );
                      }
                    },
                  );
                },
              ),
              const SizedBox(height: 20),

              // Mute/Unmute Button
              _buildActionButton(
                icon: _isMuted ? Icons.volume_off : Icons.volume_up,
                color: AppColors.white,
                label: '',
                onTap: _toggleMute,
              ),
            ],
          ),
        ),

        // Bottom Info
        Positioned(
          left: 16,
          right: 90,
          bottom: 120,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Leader Info
              GestureDetector(
                onTap: widget.onProfileTap,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.cardBackground,
                      backgroundImage: widget.reel.leaderPhotoUrl != null
                          ? CachedNetworkImageProvider(
                        widget.reel.leaderPhotoUrl!,
                      )
                          : null,
                      child: widget.reel.leaderPhotoUrl == null
                          ? const Icon(Icons.person, size: 22)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.reel.leaderName,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          shadows: [
                            Shadow(
                              offset: Offset(0, 1),
                              blurRadius: 3,
                              color: Colors.black45,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Caption
              if (widget.reel.caption != null &&
                  widget.reel.caption!.isNotEmpty)
                Text(
                  widget.reel.caption!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    shadows: [
                      Shadow(
                        offset: Offset(0, 1),
                        blurRadius: 3,
                        color: Colors.black45,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        // Video Progress Indicator
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: VideoProgressIndicator(
            _controller!,
            allowScrubbing: true,
            colors: VideoProgressColors(
              playedColor: AppColors.primary,
              bufferedColor: AppColors.white.withOpacity(0.3),
              backgroundColor: AppColors.white.withOpacity(0.1),
            ),
            padding: const EdgeInsets.symmetric(vertical: 2),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),
          if (label.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
                shadows: [
                  Shadow(
                    offset: Offset(0, 1),
                    blurRadius: 3,
                    color: Colors.black45,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
*/