import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/comment_model.dart';
import '../models/notification_model.dart';
import '../../services/firestore_service.dart';
import 'notification_repository.dart';

class CommentRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirestoreService _firestoreService = FirestoreService();
  final NotificationRepository _notificationRepository = NotificationRepository();
  final Uuid _uuid = const Uuid();

  // Add comment - with notification
  Future<void> addComment({
    required String postId,
    required String userId,
    required String userName,
    String? userPhotoUrl,
    required String text,
  }) async {
    try {
      final commentId = _uuid.v4();
      final comment = CommentModel(
        id: commentId,
        postId: postId,
        userId: userId,
        userName: userName,
        userPhotoUrl: userPhotoUrl,
        text: text,
        createdAt: DateTime.now(),
      );

      // Add comment
      await _firestore
          .collection('comments')
          .doc(commentId)
          .set(comment.toMap());

      // Increment comment count
      await _firestore.collection('posts').doc(postId).update({
        'commentsCount': FieldValue.increment(1),
      });

      // ✅ CREATE NOTIFICATION
      // Get post to find the leader (recipient)
      final post = await _firestoreService.getPost(postId);

      if (post != null) {
        await _notificationRepository.createNotification(
          recipientId: post.leaderId, // Leader receives notification
          senderId: userId,
          senderName: userName,
          senderPhotoUrl: userPhotoUrl,
          type: NotificationType.comment,
          postId: postId,
          postImageUrl: post.imageUrl,
          commentText: text,
        );
      }
    } catch (e) {
      print('Error adding comment: $e');
      rethrow;
    }
  }

  // Get comments for post
  Stream<List<CommentModel>> getCommentsStream(String postId) {
    return _firestore
        .collection('comments')
        .where('postId', isEqualTo: postId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => CommentModel.fromMap(doc.data()))
          .toList();
    });
  }

  // Delete comment
  Future<void> deleteComment(String commentId, String postId) async {
    try {
      await _firestore.collection('comments').doc(commentId).delete();

      // Decrement comment count
      await _firestore.collection('posts').doc(postId).update({
        'commentsCount': FieldValue.increment(-1),
      });
    } catch (e) {
      print('Error deleting comment: $e');
      rethrow;
    }
  }
}


