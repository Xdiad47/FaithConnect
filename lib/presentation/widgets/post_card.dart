import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/svg.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/post_model.dart';
import '../views/common/comments_screen.dart';
import 'user_avatar.dart';

class PostCard extends StatelessWidget {
  final PostModel post;
  final String currentUserId;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback? onProfileTap;
  final bool isSaved;
  final VoidCallback? onSave;

  const PostCard({
    super.key,
    required this.post,
    required this.currentUserId,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    this.onProfileTap,
    this.isSaved = false,
    this.onSave,
  });

  // ✅ Helper to format large numbers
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
    final isLiked = post.isLikedBy(currentUserId);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(
          bottom: BorderSide(
            color: AppColors.divider.withOpacity(0.5),
            width: 0.5,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Header
          InkWell(
            onTap: onProfileTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Row(
                children: [
                  // Profile Photo
                  UserAvatar(
                    name: post.leaderName,
                    photoUrl: post.leaderPhotoUrl,
                    radius: 20,
                  ),
                  const SizedBox(width: 12),

                  // Name
                  Text(
                    post.leaderName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: AppColors.black,
                    ),
                  ),

                  const Spacer(), // ✅ Push time and dots to the right

                  // Time
                  Text(
                    DateFormatter.timeAgo(post.createdAt),
                    style: TextStyle(
                      color: AppColors.textSecondary.withOpacity(0.7),
                      fontSize: 13,
                    ),
                  ),

                  // More Button (Three Dots)
                  IconButton(
                    icon: const Icon(
                      Icons.more_horiz,
                      //color: AppColors.textSecondary,
                      color: Color(0xFF121111),
                      size: 20,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      // TODO: Show options menu
                    },
                  ),
                ],
              ),
            ),
          ),


          // ✅ Caption
          if (post.caption.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                post.caption,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: AppColors.textPrimary,
                ),
              ),
            ),

          // ✅ Image
          if (post.imageUrl != null) ...[
            CachedNetworkImage(
              imageUrl: post.imageUrl!,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                height: 300,
                color: AppColors.cardBackground,
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                height: 300,
                color: AppColors.cardBackground,
                child: const Icon(Icons.error),
              ),
            ),
            const SizedBox(height: 8),
          ],

          // ✅ Action Buttons Row - PERFECT SPACING
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // ✅ Comment - SVG Icon
                Expanded(
                  child: _buildActionButtonWithSvg(
                    svgPath: 'assets/icons/comment.svg',
                    iconColor: AppColors.textPrimary,
                    count: post.commentsCount,
                    onTap: onComment,
                  ),
                ),

                // ✅ Like - Material Icon (RED HEART, BLACK TEXT)
                Expanded(
                  child: _buildActionButton(
                    icon: isLiked ? Icons.favorite : Icons.favorite_border,
                    iconColor: isLiked ? AppColors.likeRed : AppColors.textPrimary,
                    count: post.likesCount,
                    onTap: onLike,
                    keepTextBlack: true, // ✅ Keep text black even when liked
                  ),
                ),

                // ✅ Bookmark - Light Blue Background, Blue Border, Shows Actual Count
                if (onSave != null)
                  Expanded(
                    child: _buildActionButton(
                      icon: isSaved ? Icons.bookmark : Icons.bookmark_border,
                      iconColor: isSaved ? AppColors.primary : AppColors.textPrimary,
                      count: isSaved ? (post.savesCount > 0 ? post.savesCount : 1) : 0, // ✅ Show at least 1 when saved
                      onTap: onSave!,
                      backgroundColor: isSaved ? AppColors.primary.withOpacity(0.1) : null,
                      borderColor: isSaved ? AppColors.primary : null,
                      showCountWhenZero: false,
                    ),
                  ),


                // ✅ Share - SVG Icon (Rotated)
                Expanded(
                  child: _buildActionButtonWithSvg(
                    svgPath: 'assets/icons/share.svg', // ✅ Your SVG file
                    iconColor: AppColors.textPrimary,
                    count: 0,
                    onTap: onShare,
                    showCountWhenZero: false,
                    rotation: -90, // ✅ Rotate -45 degrees
                  ),
                ),

              ],
            ),
          ),


        ],
      ),
    );
  }

  // ✅ Material Icon Action Button Builder (WITH BORDER SUPPORT)
  Widget _buildActionButton({
    required IconData icon,
    required Color iconColor,
    required int count,
    required VoidCallback onTap,
    Color? backgroundColor,
    Color? borderColor,
    bool showCountWhenZero = true,
    bool keepTextBlack = false, // ✅ NEW: Option to keep text black
  }) {
    final shouldShowCount = count > 0 || (showCountWhenZero && count == 0);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: borderColor != null
              ? Border.all(color: borderColor, width: 1.5)
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: iconColor,
            ),
            if (shouldShowCount && count > 0) ...[
              const SizedBox(width: 6),
              Text(
                _formatCount(count),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: keepTextBlack
                      ? AppColors.textPrimary // ✅ Keep text black for likes
                      : (backgroundColor != null ? iconColor : AppColors.textPrimary), // Blue text for bookmark when saved
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }


  // ✅ SVG Icon Action Button Builder
  Widget _buildActionButtonWithSvg({
    required String svgPath,
    required Color iconColor,
    required int count,
    required VoidCallback onTap,
    Color? backgroundColor,
    bool showCountWhenZero = true,
    double rotation = 0,
  }) {
    final shouldShowCount = count > 0 || (showCountWhenZero && count == 0);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ✅ SVG Icon
            Transform.rotate(
              angle: rotation * (3.14159 / 180),
              child: SvgPicture.asset(
                svgPath,
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(
                  iconColor,
                  BlendMode.srcIn,
                ),
              ),
            ),
            if (shouldShowCount && count > 0) ...[
              const SizedBox(width: 6),
              Text(
                _formatCount(count),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: iconColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
