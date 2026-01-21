import 'package:cloud_firestore/cloud_firestore.dart';

class ReelModel {
  final String id;
  final String leaderId;
  final String leaderName;
  final String? leaderPhotoUrl;
  final String videoUrl;
  final String? caption;
  final List<String> likes;
  final int commentsCount;
  final DateTime createdAt;

  ReelModel({
    required this.id,
    required this.leaderId,
    required this.leaderName,
    this.leaderPhotoUrl,
    required this.videoUrl,
    this.caption,
    required this.likes,
    this.commentsCount = 0,
    required this.createdAt,
  });

  // From Firestore
  factory ReelModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    // ✅ Handle both Timestamp and null
    DateTime createdAt;
    if (data['createdAt'] != null) {
      createdAt = (data['createdAt'] as Timestamp).toDate();
    } else {
      createdAt = DateTime.now(); // Fallback
    }

    return ReelModel(
      id: doc.id,
      leaderId: data['leaderId'] ?? '',
      leaderName: data['leaderName'] ?? '',
      leaderPhotoUrl: data['leaderPhotoUrl'],
      videoUrl: data['videoUrl'] ?? '',
      caption: data['caption'],
      likes: List<String>.from(data['likes'] ?? []),
      commentsCount: data['commentsCount'] ?? 0,
      createdAt: createdAt,
    );
  }

  // To Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'leaderId': leaderId,
      'leaderName': leaderName,
      'leaderPhotoUrl': leaderPhotoUrl,
      'videoUrl': videoUrl,
      'caption': caption,
      'likes': likes,
      'commentsCount': commentsCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Check if liked by user
  bool isLikedBy(String userId) {
    return likes.contains(userId);
  }

  // Likes count
  int get likesCount => likes.length;

  // Copy with
  ReelModel copyWith({
    String? id,
    String? leaderId,
    String? leaderName,
    String? leaderPhotoUrl,
    String? videoUrl,
    String? caption,
    List<String>? likes,
    int? commentsCount,
    DateTime? createdAt,
  }) {
    return ReelModel(
      id: id ?? this.id,
      leaderId: leaderId ?? this.leaderId,
      leaderName: leaderName ?? this.leaderName,
      leaderPhotoUrl: leaderPhotoUrl ?? this.leaderPhotoUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      caption: caption ?? this.caption,
      likes: likes ?? this.likes,
      commentsCount: commentsCount ?? this.commentsCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
