import 'dart:async';  // ✅ ADD THIS IMPORT
import 'package:flutter/material.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/models/notification_model.dart';

class NotificationViewModel extends ChangeNotifier {
  final NotificationRepository _notificationRepository = NotificationRepository();

  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _errorMessage;
  String? _currentUserId;
  StreamSubscription? _notificationSubscription;  // ✅ ADD THIS

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasUnread => _unreadCount > 0;

  // ✅ FIXED: Cancel old subscription before new one
  void listenToNotifications(String userId) {
    print('═══════════════════════════════════════');
    print('🔔 NOTIFICATION VM: Starting to listen');
    print('   User ID: $userId');
    print('═══════════════════════════════════════');

    // ✅ Cancel previous listener if exists
    cancelListener();

    _currentUserId = userId;

    // ✅ Store subscription so we can cancel it later
    _notificationSubscription = _notificationRepository
        .getNotificationsStream(userId)
        .listen(
          (notifications) {
        print('🔔 NOTIFICATION VM: Received ${notifications.length} notifications');
        _notifications = notifications;
        _unreadCount = notifications.where((n) => !n.isRead).length;
        print('🔔 Unread count: $_unreadCount');
        notifyListeners();
      },
      onError: (error) {
        print('❌ NOTIFICATION VM ERROR: $error');
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  // ✅ NEW: Cancel listener and clear data
  void cancelListener() {
    print('🛑 NOTIFICATION VM: Canceling listener');
    _notificationSubscription?.cancel();
    _notificationSubscription = null;
    _notifications.clear();
    _unreadCount = 0;
    _currentUserId = null;
    _errorMessage = null;
    notifyListeners();
  }

  // Mark as read
  Future<void> markAsRead(String notificationId) async {
    if (_currentUserId == null) {
      print('❌ Cannot mark as read: No user ID');
      return;
    }

    try {
      await _notificationRepository.markAsRead(_currentUserId!, notificationId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Mark all as read
  Future<void> markAllAsRead(String userId) async {
    try {
      await _notificationRepository.markAllAsRead(userId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Load unread count
  Future<void> loadUnreadCount(String userId) async {
    try {
      _unreadCount = await _notificationRepository.getUnreadCount(userId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // ✅ NEW: Dispose cleanup
  @override
  void dispose() {
    print('🛑 NOTIFICATION VM: Disposing');
    cancelListener();
    super.dispose();
  }
}
