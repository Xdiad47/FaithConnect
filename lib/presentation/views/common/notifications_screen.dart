import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/notification_model.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/notification_viewmodel.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();

    // ✅ SAFE: Wait for build to complete before marking as read
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _markAllAsRead();
    });
  }

  Future<void> _markAllAsRead() async {
    try {
      final authViewModel = context.read<AuthViewModel>();
      final notificationViewModel = context.read<NotificationViewModel>();

      if (authViewModel.currentUser != null) {
        // Wait 2 seconds before marking as read
        await Future.delayed(const Duration(seconds: 2));

        if (mounted) {
          await notificationViewModel.markAllAsRead(authViewModel.currentUser!.id);
        }
      }
    } catch (e) {
      print('❌ Error marking notifications as read: $e');
      // Don't show error to user, just log it
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: Consumer<NotificationViewModel>(
        builder: (context, viewModel, _) {
          // ✅ FIXED: Handle loading state
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // ✅ FIXED: Handle error state
          if (viewModel.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.textSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Error loading notifications',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    viewModel.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          // ✅ FIXED: Handle empty state properly
          if (viewModel.notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 64,
                    color: AppColors.textSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No notifications yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'You\'ll see notifications here',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          // ✅ FIXED: Safe list rendering
          return ListView.separated(
            itemCount: viewModel.notifications.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              // ✅ SAFETY CHECK: Verify index is valid
              if (index < 0 || index >= viewModel.notifications.length) {
                return const SizedBox.shrink();
              }

              final notification = viewModel.notifications[index];
              return _buildNotificationItem(notification);
            },
          );
        },
      ),
    );
  }

  Widget _buildNotificationItem(NotificationModel notification) {
    return InkWell(
      onTap: () {
        // Mark as read when tapped
        context.read<NotificationViewModel>().markAsRead(notification.id);

        // TODO: Navigate to post/reel detail
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Navigation to post coming soon!'),
            duration: Duration(seconds: 1),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        color: notification.isRead
            ? AppColors.white
            : AppColors.primary.withOpacity(0.05),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sender Photo
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              backgroundImage: notification.senderPhotoUrl != null
                  ? CachedNetworkImageProvider(notification.senderPhotoUrl!)
                  : null,
              child: notification.senderPhotoUrl == null &&
                  notification.senderName.isNotEmpty  // ✅ SAFETY CHECK
                  ? Text(
                notification.senderName[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              )
                  : const Icon(Icons.person, color: AppColors.primary), // ✅ Fallback
            ),

            const SizedBox(width: 12),

            // Notification Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Message
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      children: [
                        TextSpan(
                          text: notification.senderName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        TextSpan(
                          text: notification.type == NotificationType.like
                              ? ' liked your post'
                              : notification.type == NotificationType.reelLike  // ✅ ADDED THIS
                              ? ' liked your reel'
                              : notification.type == NotificationType.comment
                              ? ' commented: '
                              : notification.type == NotificationType.follow
                              ? ' started following you'
                              : ' interacted with your content',  // ✅ UPDATED FALLBACK
                        ),
                        if (notification.commentText != null)
                          TextSpan(
                            text: notification.commentText!,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Time
                  Text(
                    DateFormatter.timeAgo(notification.createdAt),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Post Thumbnail (if exists)
            if (notification.postImageUrl != null) ...[
              const SizedBox(width: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: CachedNetworkImage(
                  imageUrl: notification.postImageUrl!,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: AppColors.cardBackground,
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: AppColors.cardBackground,
                    child: const Icon(Icons.image, size: 24),
                  ),
                ),
              ),
            ],

            // Unread Indicator
            if (!notification.isRead) ...[
              const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
