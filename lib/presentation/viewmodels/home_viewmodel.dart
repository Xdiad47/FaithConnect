import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/repositories/comment_repository.dart';
import '../../data/repositories/post_repository.dart';
import '../../data/repositories/follow_repository.dart';
import '../../data/models/post_model.dart';
import '../../services/firestore_service.dart';

class HomeViewModel extends ChangeNotifier {
  final PostRepository _postRepository = PostRepository();
  final FollowRepository _followRepository = FollowRepository();
  final CommentRepository _commentRepository = CommentRepository();
  final FirestoreService _firestoreService = FirestoreService(); // ✅ NEW

  List<PostModel> _explorePosts = [];
  List<PostModel> _followingPosts = [];
  List<String> _followedLeaderIds = [];
  Set<String> _savedPostIds = {}; // ✅ NEW

  bool _isLoading = false;
  String? _errorMessage;

  List<PostModel> get explorePosts => _explorePosts;
  List<PostModel> get followingPosts => _followingPosts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ✅ NEW: Check if post is saved
  bool isPostSaved(String postId) => _savedPostIds.contains(postId);

  // Initialize - load followed leaders and saved posts
  Future<void> initialize(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _followedLeaderIds = await _followRepository.getFollowedLeaderIds(userId);

      // ✅ NEW: Listen to saved posts
      _firestoreService.getSavedPostsStream(userId).listen((savedIds) {
        _savedPostIds = savedIds.toSet();
        notifyListeners();
      });

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Listen to explore posts
  void listenToExplorePosts() {
    _postRepository.getPostsStream(limit: 20).listen((posts) {
      _explorePosts = posts;
      notifyListeners();
    });
  }

  // Listen to following posts
  void listenToFollowingPosts() {
    if (_followedLeaderIds.isEmpty) {
      _followingPosts = [];
      notifyListeners();
      return;
    }

    _postRepository.getFollowingPostsStream(_followedLeaderIds).listen((posts) {
      _followingPosts = posts;
      notifyListeners();
    });
  }

  // Toggle like
  Future<void> toggleLike(String postId, String userId, String userName) async {
    try {
      await _postRepository.toggleLike(postId, userId, userName);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Add comment
  Future<void> addComment({
    required String postId,
    required String userId,
    required String userName,
    String? userPhotoUrl,
    required String text,
  }) async {
    try {
      await _commentRepository.addComment(
        postId: postId,
        userId: userId,
        userName: userName,
        userPhotoUrl: userPhotoUrl,
        text: text,
      );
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
      _errorMessage = 'Error sharing: $e';
      notifyListeners();
    }
  }

  // ✅ NEW: Toggle save post
  Future<void> toggleSavePost(String userId, String postId) async {
    try {
      if (_savedPostIds.contains(postId)) {
        await _firestoreService.unsavePost(userId, postId);
        _savedPostIds.remove(postId);
      } else {
        await _firestoreService.savePost(userId, postId);
        _savedPostIds.add(postId);
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error saving post: $e';
      notifyListeners();
    }
  }

  // Refresh
  Future<void> refresh(String userId) async {
    await initialize(userId);
    listenToExplorePosts();
    listenToFollowingPosts();
  }
}
