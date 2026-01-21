import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/comment_model.dart';
import '../../../data/models/post_model.dart';
import '../../../data/repositories/comment_repository.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/user_avatar.dart';

class CommentsScreen extends StatefulWidget {
  final String postId;
  final PostModel post; // ✅ NEW: Accept post data

  const CommentsScreen({
    super.key,
    required this.postId,
    required this.post,
  });

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final TextEditingController _commentController = TextEditingController();
  final CommentRepository _commentRepository = CommentRepository();
  bool _isSubmitting = false;
  bool _showMediaButtons = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitComment() async {
    if (_commentController.text.trim().isEmpty) return;

    final authViewModel = context.read<AuthViewModel>();
    final currentUser = authViewModel.currentUser;

    if (currentUser == null) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _commentRepository.addComment(
        postId: widget.postId,
        userId: currentUser.id,
        userName: currentUser.name,
        userPhotoUrl: currentUser.photoUrl,
        text: _commentController.text.trim(),
      );

      _commentController.clear();
      FocusScope.of(context).unfocus();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Comment added!'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add comment: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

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
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          widget.post.leaderName, // ✅ Leader name in header
          style: const TextStyle(
            color: AppColors.black,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.cardBackground,
              backgroundImage: widget.post.leaderPhotoUrl != null
                  ? CachedNetworkImageProvider(widget.post.leaderPhotoUrl!)
                  : null,
              child: widget.post.leaderPhotoUrl == null
                  ? const Icon(Icons.person, size: 18)
                  : null,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Original Post Section
          _buildOriginalPost(),

          const Divider(height: 1, thickness: 1),

          // Comments Label
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: AppColors.background,
            child: const Text(
              'Comments',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
          ),

          // Comments List
          Expanded(
            child: StreamBuilder<List<CommentModel>>(
              stream: _commentRepository.getCommentsStream(widget.postId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }

                final comments = snapshot.data ?? [];

                if (comments.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 64,
                          color: AppColors.textSecondary.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No comments yet',
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Be the first to comment!',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: comments.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final comment = comments[index];
                    return _buildCommentItem(comment);
                  },
                );
              },
            ),
          ),

          // Comment Input with Media Buttons
          _buildCommentInput(),
        ],
      ),
    );
  }

  // ✅ NEW: Original Post Section
  Widget _buildOriginalPost() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Post Header
          Row(
            children: [
              UserAvatar(
                name: widget.post.leaderName,
                photoUrl: widget.post.leaderPhotoUrl,
                radius: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.post.leaderName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormatter.timeAgo(widget.post.createdAt),
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.more_horiz, color: AppColors.textSecondary),
                onPressed: () {
                  // TODO: Show post options
                },
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Post Caption
          if (widget.post.caption.isNotEmpty)
            Text(
              widget.post.caption,
              style: const TextStyle(
                fontSize: 14,
                height: 1.4,
                color: AppColors.textPrimary,
              ),
            ),

          const SizedBox(height: 16),

          // Engagement Metrics Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetricSvg('assets/icons/comment.svg', widget.post.commentsCount),
              _buildLikeMetric(),
              //_buildMetric(Icons.favorite_border, widget.post.likesCount),
              _buildMetric(Icons.bookmark_border, widget.post.savesCount),
              _buildMetricSvg('assets/icons/share.svg', 0, rotation: 90), // ✅ Rotated 90°
            ],
          ),



        ],
      ),
    );
  }

  // ✅ Metric Item for SVG Icons
  Widget _buildMetricSvg(String svgPath, int count, {double rotation = 0}) {
    return Row(
      children: [
        Transform.rotate(
          angle: rotation * 3.14159 / 180, // ✅ Convert degrees to radians
          child: SvgPicture.asset(
            svgPath,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(
              AppColors.textSecondary,
              BlendMode.srcIn,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          _formatCount(count),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }


// ✅ NEW: Interactive Like Metric
  Widget _buildLikeMetric() {
    final authViewModel = context.watch<AuthViewModel>();
    final currentUser = authViewModel.currentUser;

    if (currentUser == null) {
      return _buildMetric(Icons.favorite_border, widget.post.likesCount);
    }

    final isLiked = widget.post.isLikedBy(currentUser.id);

    return GestureDetector(
      onTap: () {
        // TODO: Implement like/unlike functionality
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Like feature coming soon!'),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: Row(
        children: [
          Icon(
            isLiked ? Icons.favorite : Icons.favorite_border, // ✅ Filled if liked
            size: 18,
            color: isLiked ? Colors.red : AppColors.textSecondary, // ✅ Red if liked
          ),
          const SizedBox(width: 6),
          Text(
            _formatCount(widget.post.likesCount),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isLiked ? Color(0xFF000000) : AppColors.textPrimary, // ✅ Red text if liked
            ),
          ),
        ],
      ),
    );
  }


  // ✅ Metric Item (for engagement row)
  Widget _buildMetric(IconData icon, int count) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Text(
          _formatCount(count),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  // ✅ UPDATED: Comment Item
  Widget _buildCommentItem(CommentModel comment) {
    final authViewModel = context.watch<AuthViewModel>();
    final isOwnComment = comment.userId == authViewModel.currentUser?.id;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile Photo
          UserAvatar(
            name: comment.userName,
            photoUrl: comment.userPhotoUrl,
            radius: 20,
          ),
          const SizedBox(width: 12),

          // Comment Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name and Three Dots Row
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        comment.userName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    // Three Dots Menu (aligned with name)
                    GestureDetector(
                      onTap: () {
                        if (isOwnComment) {
                          _showDeleteConfirmation(comment);
                        } else {
                          // ✅ Coming Soon for non-owner
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Coming soon!'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8), // ✅ Reduced padding
                        child: Icon(
                          Icons.more_horiz,
                          size: 20,
                          color: Color(0xFF121111),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                // Comment Text
                Text(
                  comment.text,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 8),

                // Actions Row (Time, Reply, Heart)
                Row(
                  children: [
                    // Time
                    Text(
                      DateFormatter.timeAgo(comment.createdAt),
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(width: 20),

                    // Reply Button
                    GestureDetector(
                      onTap: () {
                        _commentController.text = '@${comment.userName} ';
                        FocusScope.of(context).requestFocus();
                      },
                      child: const Text(
                        'Reply',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),

                    const Spacer(),

                    // Like Button with Count (on the far right)
                    GestureDetector(
                      onTap: () {
                        // TODO: Implement comment like
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Coming soon!'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Icon(
                            Icons.favorite_border,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '0',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),


        ],
      ),
    );
  }


  // ✅ UPDATED: Comment Input with Media Buttons
  Widget _buildCommentInput() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE8EEF3), // ✅ Light grey-blue background
        border: Border(
          top: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ✅ Black Rounded Popup Toolbar (animated)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            height: _showMediaButtons ? 70 : 0,
            child: _showMediaButtons
                ? Center(
              child: Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2B2B2B), // ✅ Dark black/grey
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildToolbarButton(Icons.save_outlined),
                    const SizedBox(width: 32),
                    _buildToolbarButton(Icons.emoji_emotions_outlined),
                    const SizedBox(width: 32),
                    _buildToolbarButton(Icons.gif_box_outlined),
                  ],
                ),
              ),
            )
                : const SizedBox.shrink(),
          ),

          // ✅ Input Field Row
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // ✅ White Rounded Text Input
                  Expanded(
                    child: Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white, // ✅ White background
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: TextField(
                          controller: _commentController,
                          decoration: InputDecoration(
                            hintText: 'Type comment',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            hintStyle: TextStyle(
                              color: AppColors.textSecondary.withOpacity(0.4),
                              fontSize: 15,
                            ),
                          ),
                          maxLines: 1,
                          textCapitalization: TextCapitalization.sentences,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                          onChanged: (value) {
                            setState(() {});
                          },
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // ✅ + Button (Toggle toolbar)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _showMediaButtons = !_showMediaButtons;
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _showMediaButtons ? Icons.close : Icons.add_circle,
                        size: 28,
                        color: _showMediaButtons
                            ? AppColors.textSecondary
                            : const Color(0xFF666666),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // ✅ Mic/Send Button
                  GestureDetector(
                    onTap: _isSubmitting
                        ? null
                        : () {
                      if (_commentController.text.trim().isNotEmpty) {
                        _submitComment();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Voice recording coming soon!'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _commentController.text.trim().isNotEmpty
                            ? AppColors.primary
                            : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: _isSubmitting
                          ? const Padding(
                        padding: EdgeInsets.all(10),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                          : Icon(
                        _commentController.text.trim().isNotEmpty
                            ? Icons.send
                            : Icons.mic_none,
                        size: 22,
                        color: _commentController.text.trim().isNotEmpty
                            ? AppColors.white
                            : const Color(0xFF666666),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

// ✅ NEW: Toolbar Button Widget (for black popup)
  Widget _buildToolbarButton(IconData icon) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Feature coming soon!'),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }




  // ✅ Media Button Widget
  Widget _buildMediaButton(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.black,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon,
          color: AppColors.white,
          size: 22,
        ),
      ),
    );
  }

  Future<void> _showDeleteConfirmation(CommentModel comment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Comment'),
        content: const Text('Are you sure you want to delete this comment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _commentRepository.deleteComment(comment.id, widget.postId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Comment deleted'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }
}








