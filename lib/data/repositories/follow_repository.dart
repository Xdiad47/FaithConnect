
import '../../services/firestore_service.dart';

class FollowRepository {
  final FirestoreService _firestoreService = FirestoreService();

  // Follow leader
  Future<void> followLeader(String worshiperId, String leaderId) async {
    await _firestoreService.followLeader(worshiperId, leaderId);
  }

  // Unfollow leader
  Future<void> unfollowLeader(String worshiperId, String leaderId) async {
    await _firestoreService.unfollowLeader(worshiperId, leaderId);
  }

  // Check if following
  Future<bool> isFollowing(String worshiperId, String leaderId) async {
    return await _firestoreService.isFollowing(worshiperId, leaderId);
  }

  // Get followed leader IDs
  Future<List<String>> getFollowedLeaderIds(String worshiperId) async {
    return await _firestoreService.getFollowedLeaderIds(worshiperId);
  }
}
