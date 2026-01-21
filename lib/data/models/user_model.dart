import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/enums.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final Faith? faith;
  final String? bio;
  final String? photoUrl;
  final DateTime createdAt;
  final int followersCount;
  final int followingCount;
  final int postsCount;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.faith,
    this.bio,
    this.photoUrl,
    required this.createdAt,
    this.followersCount = 0,
    this.followingCount = 0,
    this.postsCount = 0,
  });

  // Convert from Firestore
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: UserRole.values.firstWhere(
            (e) => e.toString() == 'UserRole.${data['role']}',
        orElse: () => UserRole.worshiper,
      ),
      faith: data['faith'] != null
          ? Faith.values.firstWhere(
            (e) => e.toString() == 'Faith.${data['faith']}',
        orElse: () => Faith.other,
      )
          : null,
      bio: data['bio'],
      photoUrl: data['photoUrl'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      followersCount: data['followersCount'] ?? 0,
      followingCount: data['followingCount'] ?? 0,
      postsCount: data['postsCount'] ?? 0,
    );
  }

  // Convert to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'role': role.toString().split('.').last,
      'faith': faith?.toString().split('.').last,
      'bio': bio,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'followersCount': followersCount,
      'followingCount': followingCount,
      'postsCount': postsCount,
    };
  }

  // Copy with
  UserModel copyWith({
    String? name,
    String? bio,
    String? photoUrl,
    Faith? faith,
    int? followersCount,
    int? followingCount,
    int? postsCount,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      role: role,
      faith: faith ?? this.faith,
      bio: bio ?? this.bio,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      postsCount: postsCount ?? this.postsCount,
    );
  }
}
