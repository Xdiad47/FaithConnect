import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../widgets/post_card.dart';
import '../../widgets/user_avatar.dart';
import '../worshiper/chat_detail_screen.dart';

class LeaderProfileScreen extends StatefulWidget {
  final String leaderId;

  const LeaderProfileScreen({super.key, required this.leaderId});

  @override
  State<LeaderProfileScreen> createState() => _LeaderProfileScreenState();
}

class _LeaderProfileScreenState extends State<LeaderProfileScreen>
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
      _initializeProfile();
    });
  }

  Future<void> _initializeProfile() async {
    final authViewModel = context.read<AuthViewModel>();
    _currentUserId = authViewModel.currentUser?.id;

    await _profileViewModel.loadLeaderProfile(widget.leaderId, _currentUserId);
    _profileViewModel.listenToLeaderPosts(widget.leaderId);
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

            if (viewModel.leader == null) {
              return const Center(child: Text('Leader not found'));
            }

            final leader = viewModel.leader!;
            final isOwnProfile = _currentUserId == widget.leaderId;

            return DefaultTabController(
              length: 2,
              child: NestedScrollView(
                headerSliverBuilder: (context, innerBoxIsScrolled) {
                  return [
                    // App Bar
                    SliverAppBar(
                      floating: true,
                      pinned: true,
                      title: Text(
                        leader.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        maxLines: 1, // ✅ prevent overflow in appbar
                        overflow: TextOverflow.ellipsis, // ✅ shows ...
                      ),
                      actions: [
                        IconButton(
                          icon: const Icon(Icons.more_vert),
                          onPressed: () {
                            // TODO: Show options menu
                          },
                        ),
                      ],
                    ),

                    // Profile Header
                    SliverToBoxAdapter(
                      child: _buildProfileHeader(leader, isOwnProfile),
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
                            Tab(text: 'Posts'),
                            Tab(text: 'Reels'),
                          ],
                        ),
                      ),
                    ),
                  ];
                },
                body: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildPostsTab(),
                    _buildReelsTab(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProfileHeader(dynamic leader, bool isOwnProfile) {
    return Consumer<ProfileViewModel>(
      builder: (context, viewModel, _) {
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
              // Profile Photo
              UserAvatar(
                name: leader.name,
                photoUrl: leader.photoUrl,
                radius: 50,
              ),

              const SizedBox(height: 16),

              // ✅ Name (AUTO WRAP 2 lines)
              Text(
                leader.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2, // ✅ wraps to 2 lines automatically
                softWrap: true,
                overflow: TextOverflow.ellipsis, // ✅ if still long => ...
              ),

              const SizedBox(height: 8),

              // Faith Badge (safe)
              if (leader.faith != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    leader.faith!.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

              const SizedBox(height: 12),

              // Bio (safe)
              if (leader.bio != null && leader.bio!.isNotEmpty)
                Text(
                  leader.bio!,
                  textAlign: TextAlign.center,
                  maxLines: 3, // ✅ avoids huge layout / overflow issues
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textSecondary,
                  ),
                ),

              const SizedBox(height: 20),

              // Stats
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatItem('${leader.postsCount}', 'Posts'),
                  _buildStatItem('${leader.followersCount}', 'Followers'),
                  _buildStatItem('${leader.followingCount}', 'Following'),
                ],
              ),

              const SizedBox(height: 20),

              // Action Buttons
              if (!isOwnProfile) ...[
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: viewModel.isFollowing
                          ? OutlinedButton.icon(
                        onPressed: () {
                          if (_currentUserId != null) {
                            viewModel.toggleFollow(
                              _currentUserId!,
                              widget.leaderId,
                            );
                          }
                        },
                        icon: const Icon(
                          Icons.check,
                          size: 18,
                          color: AppColors.success,
                        ),
                        label: const Text(
                          'Following',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis, // ✅ safer than clip
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.success,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.success),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      )
                          : ElevatedButton.icon(
                        onPressed: () {
                          if (_currentUserId != null) {
                            viewModel.toggleFollow(
                              _currentUserId!,
                              widget.leaderId,
                            );
                          }
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text(
                          'Follow',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4A90E2),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      flex: 2,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatDetailScreen(
                                partnerId: widget.leaderId,
                                partnerName: leader.name,
                                partnerPhotoUrl: leader.photoUrl,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.chat_bubble_outline, size: 18),
                        label: const Text(
                          'Message',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis, // ✅ safer than clip
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF4A90E2),
                          side: const BorderSide(
                            color: Color(0xFF4A90E2),
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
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
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => _profileViewModel.refreshPosts(widget.leaderId),
          child: ListView.builder(
            padding: const EdgeInsets.all(6),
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
                onShare: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Share coming soon!')),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildReelsTab() {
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
        ],
      ),
    );
  }
}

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

