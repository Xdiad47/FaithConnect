import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/chat_viewmodel.dart';
import 'chat_detail_screen.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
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
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                // TODO: Search chats
              },
            ),
          ],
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
                      'Start a conversation with a religious leader',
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
                  leading: CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.cardBackground,
                    backgroundImage: partner.photoUrl != null
                        ? CachedNetworkImageProvider(partner.photoUrl!)
                        : null,
                    child: partner.photoUrl == null
                        ? const Icon(
                      Icons.person,
                      color: AppColors.textSecondary,
                    )
                        : null,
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
                    DateFormatter.timeAgo(
                      lastMessageTime.toDate(),
                    ),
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
                        builder: (_) => ChatDetailScreen(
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
}
