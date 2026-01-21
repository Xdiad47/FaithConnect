import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import '../../../core/theme/app_colors.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/notification_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/reel_viewmodel.dart';
import '../../widgets/post_card.dart';
import '../common/notifications_screen.dart';
import 'create_post_screen.dart';
import 'create_reel_screen.dart';
import 'followers_screen.dart';
import 'leader_settings_screen.dart';
import 'leader_chats_screen.dart';


class LeaderDashboardScreen extends StatefulWidget {
  const LeaderDashboardScreen({super.key});

  @override
  State<LeaderDashboardScreen> createState() => _LeaderDashboardScreenState();
}

class _LeaderDashboardScreenState extends State<LeaderDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ProfileViewModel _profileViewModel;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _profileViewModel = ProfileViewModel();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeDashboard();
    });
  }

  Future<void> _initializeDashboard() async {
    print('═══════════════════════════════════════');
    print('📊 DASHBOARD: Initializing...');
    print('═══════════════════════════════════════');

    final authViewModel = context.read<AuthViewModel>();
    _currentUserId = authViewModel.currentUser?.id;

    print('👤 Current User ID: $_currentUserId');
    print('👤 Current User Name: ${authViewModel.currentUser?.name}');

    if (_currentUserId != null) {
      // ✅ Initialize notifications
      print('🔔 Initializing notifications...');
      final notificationViewModel = context.read<NotificationViewModel>();
      notificationViewModel.listenToNotifications(_currentUserId!);

      print('📊 Loading profile and posts...');
      await _profileViewModel.loadLeaderProfile(_currentUserId!, null);
      _profileViewModel.listenToLeaderPosts(_currentUserId!);

      // ✅ Listen to leader's reels
      print('📊 Loading reels...');
      _profileViewModel.listenToLeaderReels(_currentUserId!);
    }

    print('═══════════════════════════════════════');
    print('📊 DASHBOARD: Initialization complete!');
    print('═══════════════════════════════════════');
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _profileViewModel,
      child: Scaffold(
        body: Consumer<ProfileViewModel>(
          builder: (context, viewModel, _) {
            if (viewModel.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final leader = viewModel.leader;

            if (leader == null) {
              return const Center(child: Text('Error loading profile'));
            }

            return CustomScrollView(
              slivers: [
                // App Bar
                SliverAppBar(
                  expandedHeight: 0,
                  floating: true,
                  pinned: true,
                  title: const Text(
                    'Dashboard',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  actions: [
                    // Bell icon with badge
                    Consumer<NotificationViewModel>(
                      builder: (context, notificationViewModel, _) {
                        return Stack(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.notifications_outlined),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const NotificationsScreen(),
                                  ),
                                );
                              },
                            ),
                            if (notificationViewModel.hasUnread)
                              Positioned(
                                right: 8,
                                top: 8,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: AppColors.error,
                                    shape: BoxShape.circle,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 16,
                                    minHeight: 16,
                                  ),
                                  child: Text(
                                    '${notificationViewModel.unreadCount}',
                                    style: const TextStyle(
                                      color: AppColors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LeaderSettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                // Profile Header
                SliverToBoxAdapter(
                  child: _buildProfileHeader(leader, viewModel.reels.length),
                ),

                // Tab Bar
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverAppBarDelegate(
                    TabBar(
                      controller: _tabController,
                      indicatorColor: AppColors.primary,
                      labelColor: AppColors.primary,
                      unselectedLabelColor: AppColors.textSecondary,
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                      tabs: const [
                        Tab(text: 'My Posts'),
                        Tab(text: 'Reels'),
                      ],
                    ),
                  ),
                ),

                // Tab Content
                SliverFillRemaining(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildPostsTab(),
                      _buildReelsTab(),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        floatingActionButton: _buildFAB(),
      ),
    );
  }

  Widget _buildProfileHeader(dynamic leader, int reelsCount) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(
          bottom: BorderSide(
            color: AppColors.divider,
            width: 0.5,
          ),
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.cardBackground,
            backgroundImage: leader.photoUrl != null
                ? CachedNetworkImageProvider(leader.photoUrl!)
                : null,
            child: leader.photoUrl == null
                ? const Icon(
              Icons.person,
              size: 40,
              color: AppColors.textSecondary,
            )
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            leader.name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          if (leader.faith != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                leader.faith!.displayName,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem('${leader.postsCount}', 'Posts'),
              _buildStatItem('$reelsCount', 'Reels'),
              // ✅ UPDATED: Make Followers tappable
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FollowersScreen(leaderId: _currentUserId!),
                    ),
                  );
                },
                child: _buildStatItem('${leader.followersCount}', 'Followers'),
              ),
            ],
          ),

          const SizedBox(height: 16),
          // ✅ ADD MESSAGES BUTTON
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                // Navigate to leader chats screen
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LeaderChatsScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Messages'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

        ],
      ),
    );
  }

  Widget _buildStatItem(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildPostsTab() {
    return Consumer<ProfileViewModel>(
      builder: (context, viewModel, _) {
        if (viewModel.posts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.article_outlined,
                  size: 64,
                  color: AppColors.textSecondary.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No posts yet',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tap + to create your first post',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: viewModel.posts.length,
          itemBuilder: (context, index) {
            final post = viewModel.posts[index];
            return PostCard(
              post: post,
              currentUserId: _currentUserId ?? '',
              onLike: () {
                if (_currentUserId != null) {
                  final currentUser = context.read<AuthViewModel>().currentUser;
                  viewModel.togglePostLike(
                    post.id,
                    _currentUserId!,
                    currentUser?.name ?? 'Someone',
                  );
                }
              },
              onComment: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Comments coming soon!')),
                );
              },
              onShare: () => viewModel.sharePost(post), // ✅ UPDATED
            );

          },
        );
      },
    );
  }

  Widget _buildReelsTab() {
    return Consumer<ProfileViewModel>(
      builder: (context, viewModel, _) {
        print('🎬 Building Reels Tab: ${viewModel.reels.length} reels');

        if (viewModel.reels.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.play_circle_outline,
                  size: 64,
                  color: AppColors.textSecondary.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No reels yet',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tap + to create your first reel',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(2),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
            childAspectRatio: 9 / 16,
          ),
          itemCount: viewModel.reels.length,
          itemBuilder: (context, index) {
            final reel = viewModel.reels[index];
            return _buildReelThumbnail(reel);
          },
        );
      },
    );
  }

  Widget _buildReelThumbnail(dynamic reel) {
    String getThumbnailUrl(String videoUrl) {
      if (videoUrl.contains('cloudinary.com/')) {
        final thumbnailUrl = videoUrl
            .replaceAll('/video/upload/', '/video/upload/so_0/')
            .replaceAll('.mp4', '.jpg')
            .replaceAll('.mov', '.jpg')
            .replaceAll('.avi', '.jpg');

        print('🖼️ Thumbnail URL: $thumbnailUrl');
        return thumbnailUrl;
      }
      return videoUrl;
    }

    return GestureDetector(
      onTap: () {
        print('🎬 Tapped on reel: ${reel.id}');
        print('🎬 Video URL: ${reel.videoUrl}');
        _playReel(reel);
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.black,
          border: Border.all(color: AppColors.divider, width: 0.5),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: getThumbnailUrl(reel.videoUrl),
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: AppColors.cardBackground,
                child: const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
              ),
              errorWidget: (context, url, error) {
                print('❌ Thumbnail error: $error');
                return Container(
                  color: AppColors.cardBackground,
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.play_circle_outline,
                        size: 40,
                        color: AppColors.white,
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Video',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.7),
                    Colors.transparent,
                  ],
                  stops: [0.0, 0.3],
                ),
              ),
            ),
            const Center(
              child: Icon(
                Icons.play_circle_fill,
                size: 40,
                color: Colors.white70,
              ),
            ),
            Positioned(
              bottom: 4,
              left: 4,
              right: 4,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.favorite,
                        size: 14,
                        color: AppColors.likeRed,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${reel.likesCount}',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          shadows: [
                            Shadow(
                              offset: Offset(0, 1),
                              blurRadius: 3,
                              color: Colors.black87,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.play_arrow,
                      size: 12,
                      color: AppColors.white,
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

  // ✅ Play reel in full screen
  void _playReel(dynamic reel) {
    print('🎥 Opening reel player');

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _SingleReelPlayer(
          reel: reel,
          currentUserId: _currentUserId ?? '',
          onLike: () {
            if (_currentUserId != null) {
              final currentUser = context.read<AuthViewModel>().currentUser;
              if (currentUser != null) {
                final reelViewModel = ReelViewModel();
                reelViewModel.toggleLike(
                  reel.id,
                  _currentUserId!,
                  currentUser.name,
                );
              }
            }
          },
        ),
      ),
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: () {
        _showCreateOptions();
      },
      icon: const Icon(Icons.add),
      label: const Text('Create'),
      backgroundColor: AppColors.primary,
    );
  }

  void _showCreateOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.article, color: AppColors.primary),
                title: const Text('Create Post'),
                subtitle: const Text('Share a message with photo'),
                onTap: () async {
                  Navigator.pop(context);
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CreatePostScreen(),
                    ),
                  );
                  if (_currentUserId != null) {
                    _profileViewModel.listenToLeaderPosts(_currentUserId!);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.video_library, color: AppColors.primary),
                title: const Text('Create Reel'),
                subtitle: const Text('Share a short video'),
                onTap: () async {
                  Navigator.pop(context);
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CreateReelScreen(),
                    ),
                  );
                  if (_currentUserId != null) {
                    _profileViewModel.listenToLeaderReels(_currentUserId!);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

// Custom SliverAppBarDelegate
class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context,
      double shrinkOffset,
      bool overlapsContent,
      ) {
    return Container(
      color: AppColors.white,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}

// ✅ Single Reel Player Widget
// ✅ Single Reel Player Widget
class _SingleReelPlayer extends StatefulWidget {
  final dynamic reel;
  final String currentUserId;
  final VoidCallback onLike;

  const _SingleReelPlayer({
    required this.reel,
    required this.currentUserId,
    required this.onLike,
  });

  @override
  State<_SingleReelPlayer> createState() => _SingleReelPlayerState();
}

class _SingleReelPlayerState extends State<_SingleReelPlayer> {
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
      print('🎥 Initializing video: ${widget.reel.videoUrl}');

      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.reel.videoUrl),
      );

      await _controller!.initialize();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });

        _controller!.play();
        _controller!.setLooping(true);

        print('✅ Video initialized and playing');
      }
    } catch (e) {
      print('❌ Error initializing video: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading video: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
      _controller?.setVolume(_isMuted ? 0 : 1);
    });
  }

  // ✅ NEW: Share reel
  void _shareReel() {
    final text = '''
Check out this reel by ${widget.reel.leaderName}!

${widget.reel.caption ?? 'Amazing spiritual content!'}

Join FaithConnect to see more inspiring content from religious leaders.
''';

    Share.share(
      text,
      subject: 'Reel by ${widget.reel.leaderName}',
    );
  }

  @override
  void dispose() {
    _controller?.pause();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLiked = widget.reel.isLikedBy(widget.currentUserId);

    return Scaffold(
      backgroundColor: AppColors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Video Player
          if (_isInitialized && _controller != null)
            GestureDetector(
              onTap: () {
                if (_controller!.value.isPlaying) {
                  _controller!.pause();
                } else {
                  _controller!.play();
                }
                setState(() {});
              },
              child: Center(
                child: AspectRatio(
                  aspectRatio: _controller!.value.aspectRatio,
                  child: VideoPlayer(_controller!),
                ),
              ),
            )
          else
            const Center(
              child: CircularProgressIndicator(color: AppColors.white),
            ),

          // Close Button
          Positioned(
            top: 50,
            left: 16,
            child: IconButton(
              icon: const Icon(Icons.close, color: AppColors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          // Action Buttons
          Positioned(
            right: 12,
            bottom: 100,
            child: Column(
              children: [
                // Like
                GestureDetector(
                  onTap: widget.onLike,
                  child: Column(
                    children: [
                      Icon(
                        isLiked ? Icons.favorite : Icons.favorite_border,
                        color: isLiked ? AppColors.likeRed : AppColors.white,
                        size: 32,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.reel.likesCount}',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ✅ NEW: Share
                GestureDetector(
                  onTap: _shareReel,
                  child: const Column(
                    children: [
                      Icon(
                        Icons.share,
                        color: AppColors.white,
                        size: 32,
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Share',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Mute
                IconButton(
                  icon: Icon(
                    _isMuted ? Icons.volume_off : Icons.volume_up,
                    color: AppColors.white,
                    size: 28,
                  ),
                  onPressed: _toggleMute,
                ),
              ],
            ),
          ),

          // Caption
          if (widget.reel.caption != null && widget.reel.caption!.isNotEmpty)
            Positioned(
              left: 16,
              right: 80,
              bottom: 30,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.reel.leaderName,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.reel.caption!,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

          // Progress Bar
          if (_isInitialized && _controller != null)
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
              ),
            ),
        ],
      ),
    );
  }
}

