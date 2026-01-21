import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../data/models/user_model.dart';

class LeaderCardRedesign extends StatelessWidget {
  final UserModel leader;
  final bool isFollowing;
  final bool isLoading;
  final bool showMessageButton;
  final VoidCallback onFollowToggle;
  final VoidCallback onTap;
  final VoidCallback? onMessage;

  const LeaderCardRedesign({
    super.key,
    required this.leader,
    required this.isFollowing,
    required this.isLoading,
    required this.showMessageButton,
    required this.onFollowToggle,
    required this.onTap,
    this.onMessage,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFE5E5E5),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Profile Photo with Initials Support
            _buildAvatar(),

            const SizedBox(width: 16),

            // ✅ Leader Info (takes full width)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + Verification Badge
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          leader.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      // ✅ Green Verification Badge
                      Container(
                        width: 18,
                        height: 18,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4CAF50),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  // @Username
                  Text(
                    '@${_generateUsername(leader.name)}',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary.withOpacity(0.7),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Bio
                  Text(
                    leader.bio ?? 'Curabitur interdum sem turpis sed ornare metus auctond.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary.withOpacity(0.8),
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 12),

                  // ✅ Button BELOW bio text (not on right side)
                  if (showMessageButton && onMessage != null)
                    _buildMessageButton()
                  else
                    _buildFollowButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Avatar with Initials Support
  Widget _buildAvatar() {
    if (leader.photoUrl != null && leader.photoUrl!.isNotEmpty) {
      // Show photo
      return CircleAvatar(
        radius: 32,
        backgroundColor: AppColors.cardBackground,
        backgroundImage: CachedNetworkImageProvider(leader.photoUrl!),
      );
    } else {
      // Show initials
      return CircleAvatar(
        radius: 32,
        backgroundColor: const Color(0xFFE3F2FD),
        child: Text(
          _getInitials(leader.name),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4A90E2),
          ),
        ),
      );
    }
  }

  // ✅ Get initials (PJ for Pastor Johnson, SJ for Sarah Johnson)
  String _getInitials(String name) {
    if (name.isEmpty) return '';

    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      // Take first letter of first and second word
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    // If only one word, take first letter
    return name[0].toUpperCase();
  }

  // ✅ Message Button (Blue, below bio)
  Widget _buildMessageButton() {
    return SizedBox(
      //width: double.infinity,
      width: 120,
      child: ElevatedButton(
        onPressed: onMessage,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4A90E2),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
        ),
        child: const Text(
          'Message',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ✅ Follow Button (Blue, below bio)
  Widget _buildFollowButton() {
    return SizedBox(
      width: 120,
      //width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onFollowToggle,
        style: ElevatedButton.styleFrom(
          backgroundColor: isFollowing
              ? Colors.white
              : const Color(0xFF4A90E2),
          foregroundColor: isFollowing
              ? const Color(0xFF4A90E2)
              : Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: isFollowing
                ? const BorderSide(color: Color(0xFF4A90E2), width: 1.5)
                : BorderSide.none,
          ),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(
          height: 18,
          width: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Color(0xFF4A90E2),
          ),
        )
            : Text(
          isFollowing ? 'Following' : 'Follow',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ✅ Generate username from name
  String _generateUsername(String name) {
    return name.toLowerCase().replaceAll(' ', '');
  }
}
