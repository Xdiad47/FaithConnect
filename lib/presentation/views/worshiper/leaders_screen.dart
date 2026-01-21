import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/leader_viewmodel.dart';
import '../../widgets/leader_card_redesign.dart';
import '../common/leader_profile_screen.dart';
import 'chat_detail_screen.dart';

class LeadersScreen extends StatefulWidget {
  const LeadersScreen({super.key});

  @override
  State<LeadersScreen> createState() => _LeadersScreenState();
}

class _LeadersScreenState extends State<LeadersScreen> {
  late LeaderViewModel _leaderViewModel;
  String? _currentUserId;
  bool _isMyLeadersSelected = true;
  String _selectedSort = 'Sort By';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _leaderViewModel = LeaderViewModel();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeLeaders();
    });
  }

  Future<void> _initializeLeaders() async {
    final authViewModel = context.read<AuthViewModel>();
    _currentUserId = authViewModel.currentUser?.id;

    if (_currentUserId != null) {
      await _leaderViewModel.loadLeaders(_currentUserId!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    if (_currentUserId != null) {
      await _leaderViewModel.refresh(_currentUserId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    final currentUser = authViewModel.currentUser;

    return ChangeNotifierProvider.value(
      value: _leaderViewModel,
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: AppColors.white,
          elevation: 0,
          title: const Text(
            'Religious Leaders',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
              color: AppColors.black,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () {
                  // TODO: Navigate to profile
                },
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.cardBackground,
                  backgroundImage: currentUser?.photoUrl != null
                      ? NetworkImage(currentUser!.photoUrl!)
                      : null,
                  child: currentUser?.photoUrl == null
                      ? Text(
                    _getInitials(currentUser?.name ?? ''),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  )
                      : null,
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // ✅ Custom Pill-Style Tabs
            _buildCustomTabs(),

            const SizedBox(height: 16),

            // ✅ Search Bar (changes based on selected tab)
            _buildSearchBar(),

            const SizedBox(height: 16),

            // ✅ Content
            Expanded(
              child: _isMyLeadersSelected
                  ? _buildMyLeadersTab()
                  : _buildExploreTab(),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Custom Pill-Style Tabs
  Widget _buildCustomTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _isMyLeadersSelected = true;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _isMyLeadersSelected
                      ? const Color(0xFF2B2B2B)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Text(
                  'My Leaders',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _isMyLeadersSelected
                        ? Colors.white
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _isMyLeadersSelected = false;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: !_isMyLeadersSelected
                      ? const Color(0xFF2B2B2B)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Text(
                  'Explore',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: !_isMyLeadersSelected
                        ? Colors.white
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ NEW: Dynamic Search Bar (changes based on tab)
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: _isMyLeadersSelected
          ? _buildFullWidthSearch() // ✅ My Leaders: Full width search
          : _buildSearchWithSort(), // ✅ Explore: Search + Sort By
    );
  }

  // ✅ Full Width Search (My Leaders Tab)
  Widget _buildFullWidthSearch() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Icon(
              Icons.search,
              color: AppColors.textSecondary.withOpacity(0.4),
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search',
                  border: InputBorder.none, // ✅ No border
                  enabledBorder: InputBorder.none, // ✅ No border
                  focusedBorder: InputBorder.none, // ✅ No blue border
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                  filled: false, // ✅ No fill
                  hintStyle: TextStyle(
                    color: AppColors.textSecondary.withOpacity(0.4),
                    fontSize: 14,
                  ),
                ),
                cursorColor: AppColors.primary,
                style: const TextStyle(fontSize: 14),
                onChanged: (value) {
                  // TODO: Implement search filtering
                },
              ),
            ),
          ],
        ),
      ),
    );
  }


  // ✅ Search + Sort By (Explore Tab)
  Widget _buildSearchWithSort() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16), // ✅ Add padding
      child: Row(
        children: [
          // ========== SEARCH BOX ==========
          Expanded(
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0), // ✅ Light grey
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search,
                    color: AppColors.textSecondary.withOpacity(0.4),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search Leader',
                        border: InputBorder.none, // ✅ No border
                        enabledBorder: InputBorder.none, // ✅ No border when enabled
                        focusedBorder: InputBorder.none, // ✅ No blue border when focused
                        contentPadding: EdgeInsets.zero,
                        isDense: true,
                        filled: false, // ✅ No fill
                        hintStyle: TextStyle(
                          color: AppColors.textSecondary.withOpacity(0.4),
                          fontSize: 14,
                        ),
                      ),
                      cursorColor: AppColors.primary, // ✅ Cursor color (optional)
                      style: const TextStyle(fontSize: 14),
                      onChanged: (value) {
                        // TODO: Implement search filtering
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 10),

          // ========== SORT BY DROPDOWN ==========
          Container(
            width: 120, // ✅ Adjusted width
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white, // ✅ White background
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: const Color(0xFFE0E0E0),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedSort,
                isDense: true,
                isExpanded: true,
                alignment: Alignment.centerLeft, // ✅ Left align dropdown text
                icon: Icon(
                  Icons.keyboard_arrow_down,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
                dropdownColor: Colors.white, // ✅ White dropdown menu
                menuMaxHeight: 200, // ✅ Max height for dropdown menu
                borderRadius: BorderRadius.circular(12), // ✅ Rounded dropdown menu
                items: ['Sort By', 'Trending', 'Near you', 'New']
                    .map((option) => DropdownMenuItem(
                  value: option,
                  alignment: Alignment.centerLeft, // ✅ Left align items
                  child: Text(
                    option,
                    style: TextStyle(
                      fontSize: 13,
                      color: option == 'Sort By'
                          ? AppColors.textSecondary.withOpacity(0.6)
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedSort = value;
                    });
                    // TODO: Implement sorting logic
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildMyLeadersTab() {
    return Consumer<LeaderViewModel>(
      builder: (context, viewModel, _) {
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (viewModel.myLeaders.isEmpty) {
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
                  'No leaders followed yet',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Follow religious leaders to see them here',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isMyLeadersSelected = false;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A90E2),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    'Explore Leaders',
                    style: TextStyle(fontSize: 15),
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _handleRefresh,
          child: ListView.builder(
            //padding: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.only(
              left: 16,
              right: 16,
              top: 0,
              bottom: 100, // ✅ INCREASED: Add extra bottom padding
            ),
            itemCount: viewModel.myLeaders.length,
            itemBuilder: (context, index) {
              final leader = viewModel.myLeaders[index];
              return LeaderCardRedesign(
                leader: leader,
                isFollowing: true,
                isLoading: viewModel.isLeaderLoading(leader.id),
                showMessageButton: true,
                onFollowToggle: () {
                  if (_currentUserId != null) {
                    viewModel.toggleFollow(_currentUserId!, leader.id);
                  }
                },
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LeaderProfileScreen(leaderId: leader.id),
                    ),
                  );
                },
                onMessage: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatDetailScreen(
                        partnerId: leader.id,
                        partnerName: leader.name,
                        partnerPhotoUrl: leader.photoUrl,
                      ),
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

  Widget _buildExploreTab() {
    return Consumer<LeaderViewModel>(
      builder: (context, viewModel, _) {
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (viewModel.allLeaders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.person_search,
                  size: 64,
                  color: AppColors.textSecondary.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No leaders available',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Religious leaders will appear here once they sign up',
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
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: viewModel.allLeaders.length,
            itemBuilder: (context, index) {
              final leader = viewModel.allLeaders[index];
              final isFollowing = viewModel.isFollowing(leader.id);

              return LeaderCardRedesign(
                leader: leader,
                isFollowing: isFollowing,
                isLoading: viewModel.isLeaderLoading(leader.id),
                showMessageButton: false,
                onFollowToggle: () {
                  if (_currentUserId != null) {
                    viewModel.toggleFollow(_currentUserId!, leader.id);
                  }
                },
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LeaderProfileScreen(leaderId: leader.id),
                    ),
                  );
                },
                onMessage: null,
              );
            },
          ),
        );
      },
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
}
