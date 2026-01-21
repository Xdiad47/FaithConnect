import 'package:flutter/material.dart';
import '../../data/repositories/chat_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/models/message_model.dart';
import '../../data/models/user_model.dart';

class ChatViewModel extends ChangeNotifier {
  final ChatRepository _chatRepository = ChatRepository();
  final UserRepository _userRepository = UserRepository();

  List<Map<String, dynamic>> _chats = [];
  List<MessageModel> _messages = [];
  UserModel? _chatPartner;
  bool _isLoading = false;
  bool _isSending = false;
  String? _errorMessage;

  List<Map<String, dynamic>> get chats => _chats;
  List<MessageModel> get messages => _messages;
  UserModel? get chatPartner => _chatPartner;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get errorMessage => _errorMessage;

  // Listen to user's chats
  void listenToChats(String userId) {
    _chatRepository.getUserChatsStream(userId).listen((chats) async {
      _chats = chats;

      // Load chat partner info for each chat
      for (var chat in _chats) {
        final participants = List<String>.from(chat['participants'] ?? []);
        final partner = await _chatRepository.getChatPartner(participants, userId);
        chat['partnerInfo'] = partner;
      }

      notifyListeners();
    });
  }

  // Listen to messages in a chat
  void listenToMessages(String userId1, String userId2) {
    _chatRepository.getMessagesStream(
      userId1: userId1,
      userId2: userId2,
    ).listen((messages) {
      _messages = messages;
      notifyListeners();
    });
  }

  // Load chat partner info
  Future<void> loadChatPartner(String partnerId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _chatPartner = await _userRepository.getUser(partnerId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Send message
  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    if (text.trim().isEmpty) return;

    _isSending = true;
    notifyListeners();

    try {
      await _chatRepository.sendMessage(
        senderId: senderId,
        receiverId: receiverId,
        text: text.trim(),
      );
      _isSending = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isSending = false;
      notifyListeners();
    }
  }

  // Mark messages as read
  Future<void> markAsRead({
    required String userId1,
    required String userId2,
    required String currentUserId,
  }) async {
    await _chatRepository.markMessagesAsRead(
      userId1: userId1,
      userId2: userId2,
      currentUserId: currentUserId,
    );
  }
}
