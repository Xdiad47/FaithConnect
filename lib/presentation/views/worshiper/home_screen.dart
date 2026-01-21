import 'package:faithconnect/presentation/views/worshiper/reels_screen.dart';
import 'package:faithconnect/presentation/views/worshiper/worshiper_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/notification_viewmodel.dart';
import '../../widgets/post_card.dart';
import '../common/comments_screen.dart';
import '../common/leader_profile_screen.dart';
import '../common/notifications_screen.dart';
import 'chats_screen.dart';
import 'leaders_screen.dart';

class HomeScreenContent extends StatefulWidget {
  const HomeScreenContent({super.key});

  @override
  State<HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends State<HomeScreenContent>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  late TabController _tabController;
  late HomeViewModel _homeViewModel;
  String? _currentUserId;
  int _currentNavIndex = 0;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _homeViewModel = HomeViewModel();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeHome();
    });
  }

  Future<void> _initializeHome() async {
    final authViewModel = context.read<AuthViewModel>();
    _currentUserId = authViewModel.currentUser?.id;

    if (_currentUserId != null) {
      final notificationViewModel = context.read<NotificationViewModel>();
      notificationViewModel.listenToNotifications(_currentUserId!);

      await _homeViewModel.initialize(_currentUserId!);
      _homeViewModel.listenToExplorePosts();
      _homeViewModel.listenToFollowingPosts();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    if (_currentUserId != null) {
      await _homeViewModel.refresh(_currentUserId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return ChangeNotifierProvider.value(
      value: _homeViewModel,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          elevation: 0,
          backgroundColor: AppColors.white,
          titleSpacing: 16,
          centerTitle: false, // ✅ ADDED: This makes title left-aligned
          title: const Text(
            'Home Feed',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
              color: AppColors.black,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const WorshiperSettingsScreen(),
                    ),
                  );
                },
                child: Consumer<AuthViewModel>(
                  builder: (context, authViewModel, _) {
                    final user = authViewModel.currentUser;
                    return CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primary,
                      backgroundImage: user?.photoUrl != null
                          ? NetworkImage(user!.photoUrl!)
                          : null,
                      child: user?.photoUrl == null
                          ? Text(
                        user?.name.substring(0, 1).toUpperCase() ?? 'U',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                          : null,
                    );
                  },
                ),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Column(
              children: [
                // ✅ UPDATED: Tabs with grey background container
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground, // ✅ Light grey background
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Row(
                      children: [
                        // Explore Tab
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _tabController.animateTo(0),
                            child: AnimatedBuilder(
                              animation: _tabController,
                              builder: (context, child) {
                                final isSelected = _tabController.index == 0;
                                return Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.black : Colors.transparent,
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Explore',
                                    style: TextStyle(
                                     // color: isSelected ? AppColors.white : AppColors.textSecondary,
                                      color: isSelected ? AppColors.white : const Color(0xFF121111),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        // Following Tab
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _tabController.animateTo(1),
                            child: AnimatedBuilder(
                              animation: _tabController,
                              builder: (context, child) {
                                final isSelected = _tabController.index == 1;
                                return Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.black : Colors.transparent, // ✅ ADDED
                                    borderRadius: BorderRadius.circular(22), // ✅ ADDED
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Following',
                                    style: TextStyle(
                                      //color: isSelected ? AppColors.white : AppColors.textSecondary, // ✅ CHANGED: white when selected
                                      color: isSelected ? AppColors.white : const Color(0xFF121111),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                      ],
                    ),
                  ),
                ),
                const Divider(height: 1, thickness: 1),
              ],
            ),
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildExploreTab(),
            _buildFollowingTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildExploreTab() {
    return Consumer<HomeViewModel>(
      builder: (context, viewModel, _) {
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (viewModel.explorePosts.isEmpty) {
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
                  'Posts from religious leaders will appear here',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _handleRefresh,
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 100),
            itemCount: viewModel.explorePosts.length,
            itemBuilder: (context, index) {
              final post = viewModel.explorePosts[index];
              return PostCard(
                post: post,
                currentUserId: _currentUserId ?? '',
                isSaved: viewModel.isPostSaved(post.id),
                onLike: () {
                  if (_currentUserId != null) {
                    final currentUser = context.read<AuthViewModel>().currentUser;
                    viewModel.toggleLike(post.id, _currentUserId!, currentUser?.name ?? 'Someone');
                  }
                },
                onComment: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CommentsScreen(
                        postId: post.id,
                        post: post, // ✅ ADD THIS
                      ),
                    ),
                  );
                },

                onShare: () => viewModel.sharePost(post),
                onSave: () {
                  if (_currentUserId != null) {
                    viewModel.toggleSavePost(_currentUserId!, post.id);
                  }
                },
                onProfileTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LeaderProfileScreen(leaderId: post.leaderId),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildFollowingTab() {
    return Consumer<HomeViewModel>(
      builder: (context, viewModel, _) {
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (viewModel.followingPosts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.people_outline,
                  size: 64,
                  color: AppColors.textSecondary.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No posts from leaders you follow',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Follow religious leaders to see their posts here',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _handleRefresh,
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 100),
            itemCount: viewModel.followingPosts.length,
            itemBuilder: (context, index) {
              final post = viewModel.followingPosts[index];
              return PostCard(
                post: post,
                currentUserId: _currentUserId ?? '',
                isSaved: viewModel.isPostSaved(post.id),
                onLike: () {
                  if (_currentUserId != null) {
                    final currentUser = context.read<AuthViewModel>().currentUser;
                    viewModel.toggleLike(post.id, _currentUserId!, currentUser?.name ?? 'Someone');
                  }
                },
                onComment: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CommentsScreen(
                        postId: post.id,
                        post: post, // ✅ ADD THIS
                      ),
                    ),
                  );
                },

                onShare: () => viewModel.sharePost(post),
                onSave: () {
                  if (_currentUserId != null) {
                    viewModel.toggleSavePost(_currentUserId!, post.id);
                  }
                },
                onProfileTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LeaderProfileScreen(leaderId: post.leaderId),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
