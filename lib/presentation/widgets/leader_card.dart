import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/user_model.dart';
import 'user_avatar.dart';

class LeaderCard extends StatefulWidget {
  final UserModel leader;
  final bool isFollowing;
  final VoidCallback onFollowToggle;
  final VoidCallback onTap;
  final bool isLoading;
  final bool showMessageButton; // ✅ NEW
  final VoidCallback? onMessage; // ✅ NEW

  const LeaderCard({
    super.key,
    required this.leader,
    required this.isFollowing,
    required this.onFollowToggle,
    required this.onTap,
    this.isLoading = false,
    this.showMessageButton = false, // ✅ NEW - Default false
    this.onMessage, // ✅ NEW
  });

  @override
  State<LeaderCard> createState() => _LeaderCardState();
}

class _LeaderCardState extends State<LeaderCard> {
  late bool _isFollowing;
  late bool _isProcessing;

  @override
  void initState() {
    super.initState();
    _isFollowing = widget.isFollowing;
    _isProcessing = widget.isLoading;
  }

  @override
  void didUpdateWidget(LeaderCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFollowing != widget.isFollowing) {
      _isFollowing = widget.isFollowing;
    }
    if (oldWidget.isLoading != widget.isLoading) {
      _isProcessing = widget.isLoading;
    }
  }

  void _handleFollowToggle() {
    setState(() {
      _isFollowing = !_isFollowing;
      _isProcessing = true;
    });

    print('🔘 Button tapped! New state: $_isFollowing');

    widget.onFollowToggle();

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border(
            bottom: BorderSide(
              color: AppColors.divider,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            // Profile Photo with Initials
            UserAvatar(
              name: widget.leader.name,
              photoUrl: widget.leader.photoUrl,
              radius: 30,
            ),

            const SizedBox(width: 16),

            // Leader Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.leader.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (widget.leader.faith != null)
                    Text(
                      widget.leader.faith!.displayName,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.leader.followersCount} followers',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // ✅ UPDATED: Buttons (Follow + Message if showMessageButton is true)
            Column(
              children: [
                // Follow Button
                SizedBox(
                  width: 100,
                  child: _isFollowing
                      ? OutlinedButton(
                    onPressed: _isProcessing ? null : _handleFollowToggle,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.success),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.success,
                      ),
                    )
                        : const Text(
                      'Following',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.success,
                      ),
                    ),
                  )
                      : ElevatedButton(
                    onPressed: _isProcessing ? null : _handleFollowToggle,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                        : const Text(
                      'Follow',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ),

                // ✅ NEW: Message Button (only shown if showMessageButton is true)
                if (widget.showMessageButton && widget.onMessage != null) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 100,
                    child: OutlinedButton.icon(
                      onPressed: widget.onMessage,
                      icon: const Icon(
                        Icons.chat_bubble_outline,
                        size: 14,
                      ),
                      label: const Text(
                        'Message',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
