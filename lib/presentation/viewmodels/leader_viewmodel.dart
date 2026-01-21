import 'package:flutter/material.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/repositories/follow_repository.dart';
import '../../data/models/user_model.dart';

class LeaderViewModel extends ChangeNotifier {
  final UserRepository _userRepository = UserRepository();
  final FollowRepository _followRepository = FollowRepository();

  List<UserModel> _allLeaders = [];
  List<UserModel> _myLeaders = [];
  Map<String, bool> _followingStatus = {};
  Map<String, bool> _loadingStatus = {}; // ✅ Track loading per leader

  bool _isLoading = false;
  String? _errorMessage;

  List<UserModel> get allLeaders => _allLeaders;
  List<UserModel> get myLeaders => _myLeaders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Check if following a leader
  bool isFollowing(String leaderId) {
    return _followingStatus[leaderId] ?? false;
  }

  // ✅ NEW: Check if a specific leader action is loading
  bool isLeaderLoading(String leaderId) {
    return _loadingStatus[leaderId] ?? false;
  }

  // Load all leaders
  Future<void> loadLeaders(String currentUserId) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Get all leaders
      _allLeaders = await _userRepository.getLeaders();
      print('🔍 DEBUG: Found ${_allLeaders.length} leaders'); // ✅ DEBUG

      // Get followed leader IDs
      final followedIds = await _followRepository.getFollowedLeaderIds(currentUserId);
      print('🔍 DEBUG: Following ${followedIds.length} leaders'); // ✅ DEBUG

      // Update following status
      for (var leader in _allLeaders) {
        _followingStatus[leader.id] = followedIds.contains(leader.id);
      }

      // Filter my leaders
      _myLeaders = _allLeaders
          .where((leader) => _followingStatus[leader.id] == true)
          .toList();

      print('🔍 DEBUG: My Leaders: ${_myLeaders.length}'); // ✅ DEBUG

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ DEBUG: Error loading leaders: $e'); // ✅ DEBUG
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ UPDATED: Toggle follow with optimistic update
  Future<void> toggleFollow(String worshiperId, String leaderId) async {
    final isCurrentlyFollowing = _followingStatus[leaderId] ?? false;

    // Set loading state
    _loadingStatus[leaderId] = true;
    notifyListeners();

    // OPTIMISTIC UPDATE - Update following status immediately
    _followingStatus[leaderId] = !isCurrentlyFollowing;

    // Update my leaders list immediately
    _myLeaders = _allLeaders
        .where((leader) => _followingStatus[leader.id] == true)
        .toList();

    notifyListeners(); // Update UI immediately

    try {
      // Perform actual follow/unfollow
      if (isCurrentlyFollowing) {
        await _followRepository.unfollowLeader(worshiperId, leaderId);
      } else {
        await _followRepository.followLeader(worshiperId, leaderId);
      }

      // ✅ REFRESH: Reload leaders from Firestore to get correct counts
      await loadLeaders(worshiperId);

    } catch (e) {
      // ERROR: Revert optimistic update
      _followingStatus[leaderId] = isCurrentlyFollowing;

      // Revert my leaders list
      _myLeaders = _allLeaders
          .where((leader) => _followingStatus[leader.id] == true)
          .toList();

      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      // Clear loading state
      _loadingStatus[leaderId] = false;
      notifyListeners();
    }
  }

  // Refresh
  Future<void> refresh(String currentUserId) async {
    await loadLeaders(currentUserId);
  }
}


