import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String leaderId;
  final String leaderName;
  final String? leaderPhotoUrl;
  final String caption;
  final String? imageUrl;
  final List<String> likes;
  final List<String> savedBy; // ✅ NEW: Track who saved this post
  final int commentsCount;
  final DateTime createdAt;

  PostModel({
    required this.id,
    required this.leaderId,
    required this.leaderName,
    this.leaderPhotoUrl,
    required this.caption,
    this.imageUrl,
    required this.likes,
    this.savedBy = const [], // ✅ NEW: Default empty list
    this.commentsCount = 0,
    required this.createdAt,
  });

  // Convert from Firestore
  factory PostModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PostModel(
      id: doc.id,
      leaderId: data['leaderId'] ?? '',
      leaderName: data['leaderName'] ?? '',
      leaderPhotoUrl: data['leaderPhotoUrl'],
      caption: data['caption'] ?? '',
      imageUrl: data['imageUrl'],
      likes: List<String>.from(data['likes'] ?? []),
      savedBy: List<String>.from(data['savedBy'] ?? []), // ✅ NEW
      commentsCount: data['commentsCount'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // Convert to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'leaderId': leaderId,
      'leaderName': leaderName,
      'leaderPhotoUrl': leaderPhotoUrl,
      'caption': caption,
      'imageUrl': imageUrl,
      'likes': likes,
      'savedBy': savedBy, // ✅ NEW
      'commentsCount': commentsCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Check if user liked this post
  bool isLikedBy(String userId) {
    return likes.contains(userId);
  }

  // ✅ NEW: Check if user saved this post
  bool isSavedBy(String userId) {
    return savedBy.contains(userId);
  }

  // Get like count
  int get likesCount => likes.length;

  // ✅ NEW: Get saves count
  int get savesCount => savedBy.length;

  // Copy with
  PostModel copyWith({
    List<String>? likes,
    List<String>? savedBy, // ✅ NEW
    int? commentsCount,
  }) {
    return PostModel(
      id: id,
      leaderId: leaderId,
      leaderName: leaderName,
      leaderPhotoUrl: leaderPhotoUrl,
      caption: caption,
      imageUrl: imageUrl,
      likes: likes ?? this.likes,
      savedBy: savedBy ?? this.savedBy, // ✅ NEW
      commentsCount: commentsCount ?? this.commentsCount,
      createdAt: createdAt,
    );
  }
}
