import 'package:cloud_firestore/cloud_firestore.dart';

class FollowModel {
  final String id;
  final String worshiperId;
  final String leaderId;
  final DateTime createdAt;

  FollowModel({
    required this.id,
    required this.worshiperId,
    required this.leaderId,
    required this.createdAt,
  });

  // Convert from Firestore
  factory FollowModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FollowModel(
      id: doc.id,
      worshiperId: data['worshiperId'] ?? '',
      leaderId: data['leaderId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // Convert to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'worshiperId': worshiperId,
      'leaderId': leaderId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
