import 'package:flutter/material.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/repositories/post_repository.dart';
import '../../data/repositories/follow_repository.dart';
import '../../data/repositories/reel_repository.dart'; // ✅ ADD THIS
import '../../data/models/user_model.dart';
import '../../data/models/post_model.dart';
import '../../data/models/reel_model.dart'; // ✅ ADD THIS
import 'package:share_plus/share_plus.dart';


class ProfileViewModel extends ChangeNotifier {
  final UserRepository _userRepository = UserRepository();
  final PostRepository _postRepository = PostRepository();
  final FollowRepository _followRepository = FollowRepository();
  final ReelRepository _reelRepository = ReelRepository(); // ✅ ADD THIS

  UserModel? _leader;
  List<PostModel> _posts = [];
  List<ReelModel> _reels = []; // ✅ ADD THIS
  bool _isFollowing = false;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get leader => _leader;
  List<PostModel> get posts => _posts;
  List<ReelModel> get reels => _reels; // ✅ ADD THIS
  bool get isFollowing => _isFollowing;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load leader profile
  Future<void> loadLeaderProfile(String leaderId, String? currentUserId) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Get leader info
      _leader = await _userRepository.getUser(leaderId);

      // Check if following (if user is logged in)
      if (currentUserId != null && currentUserId != leaderId) {
        _isFollowing = await _followRepository.isFollowing(currentUserId, leaderId);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Listen to leader's posts
  void listenToLeaderPosts(String leaderId) {
    _postRepository.getLeaderPostsStream(leaderId).listen((posts) {
      _posts = posts;
      notifyListeners();
    });
  }

  // ✅ NEW: Listen to leader's reels
  void listenToLeaderReels(String leaderId) {
    print('═══════════════════════════════════════');
    print('👤 PROFILE VM: Starting to listen to leader reels');
    print('   Leader ID: $leaderId');
    print('═══════════════════════════════════════');

    _reelRepository.getLeaderReelsStream(leaderId).listen(
          (reels) {
        print('👤 PROFILE VM: Received ${reels.length} reels for leader');
        for (var reel in reels) {
          print('   - Reel: ${reel.caption ?? "(no caption)"} - ${reel.likesCount} likes');
        }
        _reels = reels;
        notifyListeners();
      },
      onError: (error) {
        print('❌ PROFILE VM ERROR: $error');
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  // Toggle follow
  Future<void> toggleFollow(String worshiperId, String leaderId) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_isFollowing) {
        await _followRepository.unfollowLeader(worshiperId, leaderId);
        _isFollowing = false;
      } else {
        await _followRepository.followLeader(worshiperId, leaderId);
        _isFollowing = true;
      }

      // Reload leader profile to get correct counts
      await loadLeaderProfile(leaderId, worshiperId);

    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Toggle like on post
  Future<void> togglePostLike(String postId, String userId, String userName) async {
    try {
      await _postRepository.toggleLike(postId, userId, userName);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }


  // ✅ NEW: Share post
  Future<void> sharePost(PostModel post) async {
    try {
      final text = '''
Check out this post by ${post.leaderName}!

${post.caption}

Join FaithConnect to connect with religious leaders.
''';

      await Share.share(
        text,
        subject: 'Post by ${post.leaderName}',
      );
    } catch (e) {
      print('❌ Error sharing post: $e');
    }
  }

// ✅ NEW: Share reel
  Future<void> shareReel(ReelModel reel) async {
    try {
      final text = '''
Check out this reel by ${reel.leaderName}!

${reel.caption ?? 'Amazing spiritual content!'}

Join FaithConnect to see more inspiring content from religious leaders.
''';

      await Share.share(
        text,
        subject: 'Reel by ${reel.leaderName}',
      );
    } catch (e) {
      print('❌ Error sharing reel: $e');
    }
  }


  Future<void> refreshPosts(String leaderId) async {
    try {
      final freshPosts = await _postRepository.getLeaderPostsOnce(leaderId);
      _posts = freshPosts;
      notifyListeners();
      print('✅ ProfileViewModel: Refreshed ${freshPosts.length} posts');
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }




}
