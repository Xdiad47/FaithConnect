import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/chat_viewmodel.dart';
import 'leader_chat_detail_screen.dart';
import '../../widgets/user_avatar.dart';

class LeaderChatsScreen extends StatefulWidget {
  const LeaderChatsScreen({super.key});

  @override
  State<LeaderChatsScreen> createState() => _LeaderChatsScreenState();
}

class _LeaderChatsScreenState extends State<LeaderChatsScreen> {
  late ChatViewModel _chatViewModel;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _chatViewModel = ChatViewModel();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeChats();
    });
  }

  Future<void> _initializeChats() async {
    final authViewModel = context.read<AuthViewModel>();
    _currentUserId = authViewModel.currentUser?.id;

    if (_currentUserId != null) {
      _chatViewModel.listenToChats(_currentUserId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _chatViewModel,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Messages',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: Consumer<ChatViewModel>(
          builder: (context, viewModel, _) {
            if (viewModel.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (viewModel.chats.isEmpty) {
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
                      'No messages yet',
                      style: TextStyle(
                        fontSize: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Messages from worshipers will appear here',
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

            return ListView.builder(
              itemCount: viewModel.chats.length,
              itemBuilder: (context, index) {
                final chat = viewModel.chats[index];
                final partner = chat['partnerInfo'];
                final lastMessage = chat['lastMessage'] ?? '';
                final lastMessageTime = chat['lastMessageTime'];

                if (partner == null) {
                  return const SizedBox.shrink();
                }

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: UserAvatar(
                    name: partner.name,
                    photoUrl: partner.photoUrl,
                    radius: 28,
                  ),
                  title: Text(
                    partner.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  trailing: lastMessageTime != null
                      ? Text(
                    _formatTime(lastMessageTime.toDate()),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  )
                      : null,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LeaderChatDetailScreen(
                          partnerId: partner.id,
                          partnerName: partner.name,
                          partnerPhotoUrl: partner.photoUrl,
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}
