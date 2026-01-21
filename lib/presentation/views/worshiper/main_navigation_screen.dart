import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'home_screen.dart';
import 'leaders_screen.dart';
import 'reels_screen.dart';
import 'chats_screen.dart';
import '../common/notifications_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: [
          const HomeScreenContent(),
          const LeadersScreen(),
          ReelsScreen(
            onBackToHome: () {
              // ✅ Go back to home (index 0)
              _onNavTap(0);
            },
          ), // ✅ CHANGED: Pass callback
          const ChatsScreen(),
          const NotificationsScreen(),
        ],
      ),
      bottomNavigationBar: _buildFloatingBottomNav(),
    );
  }


  Widget _buildFloatingBottomNav() {
    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, bottom: 24),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 24,
            spreadRadius: 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem('assets/icons/home_outline.png', 0),
          _buildNavItem('assets/icons/people.svg', 1),
          _buildNavItem('assets/icons/reels.svg', 2),
          _buildNavItem('assets/icons/message.svg', 3),
          _buildNavItem('assets/icons/notifications.svg', 4),
        ],
      ),
    );
  }

  Widget _buildNavItem(String iconPath, int index) {
    final isSelected = _currentIndex == index;
    final isSvg = iconPath.toLowerCase().endsWith('.svg'); // ✅ Check file type

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _onNavTap(index),
        borderRadius: BorderRadius.circular(50),
        splashColor: AppColors.white.withOpacity(0.2),
        highlightColor: AppColors.white.withOpacity(0.1),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.white : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: isSvg
              ? SvgPicture.asset(
            iconPath,
            width: 26,
            height: 26,
            colorFilter: ColorFilter.mode(
              isSelected ? AppColors.black : AppColors.white,
              BlendMode.srcIn,
            ),
          )
              : Image.asset(
            iconPath,
            width: 26,
            height: 26,
            color: isSelected ? AppColors.black : AppColors.white,
          ),
        ),
      ),
    );
  }

}
