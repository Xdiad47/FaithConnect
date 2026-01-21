import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType {
  like,
  comment,
  follow,
  reelLike,  // ✅ Added for reel likes
}

class NotificationModel {
  final String id;
  final String recipientId; // Leader who receives notification
  final String senderId; // Worshiper who triggered it
  final String senderName;
  final String? senderPhotoUrl;
  final NotificationType type;
  final String postId;
  final String? postImageUrl;
  final String? commentText;
  final DateTime createdAt;
  final bool isRead;

  NotificationModel({
    required this.id,
    required this.recipientId,
    required this.senderId,
    required this.senderName,
    this.senderPhotoUrl,
    required this.type,
    required this.postId,
    this.postImageUrl,
    this.commentText,
    required this.createdAt,
    this.isRead = false,
  });

  String get message {
    switch (type) {
      case NotificationType.like:
        return '$senderName liked your post';
      case NotificationType.reelLike:  // ✅ ADDED THIS CASE
        return '$senderName liked your reel';
      case NotificationType.comment:
        return '$senderName commented: ${commentText ?? ""}';
      case NotificationType.follow:
        return '$senderName started following you';
    }
  }

  // To Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'recipientId': recipientId,
      'senderId': senderId,
      'senderName': senderName,
      'senderPhotoUrl': senderPhotoUrl,
      'type': type.name,
      'postId': postId,
      'postImageUrl': postImageUrl,
      'commentText': commentText,
      'createdAt': Timestamp.fromDate(createdAt),
      'isRead': isRead,
    };
  }

  // From Firestore
  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    // ✅ FIX: Handle both 'senderName' and 'actorName' field names
    final String displayName = map['senderName'] ??
        map['actorName'] ??
        'Someone';

    final String userId = map['senderId'] ??
        map['actorId'] ??
        '';

    final String? photoUrl = map['senderPhotoUrl'] ??
        map['actorPhotoUrl'];

    return NotificationModel(
      id: map['id'] ?? '',
      recipientId: map['recipientId'] ?? '',
      senderId: userId,  // ✅ Use the resolved userId
      senderName: displayName,  // ✅ Use the resolved name
      senderPhotoUrl: photoUrl,  // ✅ Use the resolved photo
      type: _parseNotificationType(map['type']),  // ✅ Better parsing
      postId: map['postId'] ?? map['reelId'] ?? '',  // ✅ Handle reels too
      postImageUrl: map['postImageUrl'],
      commentText: map['commentText'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: map['isRead'] ?? false,
    );
  }

  // ✅ NEW: Better type parsing helper
  static NotificationType _parseNotificationType(String? type) {
    if (type == null) return NotificationType.like;

    // Handle both 'like' and 'reel_like'
    if (type == 'reel_like') return NotificationType.reelLike;
    if (type.contains('like')) return NotificationType.like;
    if (type.contains('comment')) return NotificationType.comment;
    if (type.contains('follow')) return NotificationType.follow;

    return NotificationType.like;
  }

  // Copy with
  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      recipientId: recipientId,
      senderId: senderId,
      senderName: senderName,
      senderPhotoUrl: senderPhotoUrl,
      type: type,
      postId: postId,
      postImageUrl: postImageUrl,
      commentText: commentText,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
    );
  }
}
