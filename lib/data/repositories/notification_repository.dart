import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/notification_model.dart';

class NotificationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  // ✅ UPDATED: Create notification in user's subcollection
  Future<void> createNotification({
    required String recipientId,
    required String senderId,
    required String senderName,
    String? senderPhotoUrl,
    required NotificationType type,
    String? postId,  // ✅ Make optional
    String? reelId,  // ✅ Add reelId
    String? postImageUrl,
    String? commentText,
  }) async {
    try {
      if (recipientId == senderId) return;

      print('🔔 Creating notification for user: $recipientId');

      final notificationId = _uuid.v4();

      // ✅ STANDARDIZED FIELDS - Always use these names
      final notificationData = {
        'id': notificationId,
        'recipientId': recipientId,
        'senderId': senderId,  // ✅ Always 'senderId'
        'senderName': senderName,  // ✅ Always 'senderName'
        'senderPhotoUrl': senderPhotoUrl,
        'type': type.name,
        'postId': postId,
        'reelId': reelId,  // ✅ Add reelId for reels
        'postImageUrl': postImageUrl,
        'commentText': commentText,
        'createdAt': Timestamp.fromDate(DateTime.now()),
        'isRead': false,
      };

      await _firestore
          .collection('users')
          .doc(recipientId)
          .collection('notifications')
          .doc(notificationId)
          .set(notificationData);

      print('✅ Notification created: $notificationId');
    } catch (e) {
      print('❌ Error creating notification: $e');
      rethrow;
    }
  }


  // ✅ UPDATED: Get notifications stream from user's subcollection
  Stream<List<NotificationModel>> getNotificationsStream(String userId) {
    print('🔔 Listening to notifications for user: $userId');

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      print('🔔 Received ${snapshot.docs.length} notifications');

      return snapshot.docs
          .map((doc) => NotificationModel.fromMap(doc.data()))
          .toList();
    });
  }

  // ✅ UPDATED: Mark as read in user's subcollection
  Future<void> markAsRead(String userId, String notificationId) async {
    try {
      print('📖 Marking notification as read: $notificationId');

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .doc(notificationId)
          .update({'isRead': true});

      print('✅ Notification marked as read');
    } catch (e) {
      print('❌ Error marking notification as read: $e');
      rethrow;
    }
  }

  // ✅ UPDATED: Mark all as read in user's subcollection
  Future<void> markAllAsRead(String userId) async {
    try {
      print('📖 Marking all notifications as read for user: $userId');

      final batch = _firestore.batch();
      final notifications = await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .where('isRead', isEqualTo: false)
          .get();

      print('📖 Found ${notifications.docs.length} unread notifications');

      for (var doc in notifications.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();
      print('✅ All notifications marked as read');
    } catch (e) {
      print('❌ Error marking all as read: $e');
      rethrow;
    }
  }

  // ✅ UPDATED: Get unread count from user's subcollection
  Future<int> getUnreadCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .where('isRead', isEqualTo: false)
          .count()
          .get();

      final count = snapshot.count ?? 0;
      print('🔔 Unread count for $userId: $count');
      return count;
    } catch (e) {
      print('❌ Error getting unread count: $e');
      return 0;
    }
  }
}
