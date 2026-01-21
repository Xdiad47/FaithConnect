import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/models/follow_model.dart';
import '../data/models/message_model.dart';
import '../data/models/post_model.dart';
import '../data/models/reel_model.dart';
import '../data/models/user_model.dart';

import '../../core/constants/firebase_constants.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference collection(String collectionName) {
    return _firestore.collection(collectionName);
  }

  // ============ USERS ============

  // Create user
  Future<void> createUser(UserModel user) async {
    await _firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(user.id)
        .set(user.toFirestore());
  }

  // Get user by ID
  Future<UserModel?> getUser(String userId) async {
    final doc = await _firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(userId)
        .get();

    if (doc.exists) {
      return UserModel.fromFirestore(doc);
    }
    return null;
  }

  // Get user stream (real-time)
  Stream<UserModel?> getUserStream(String userId) {
    return _firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  // Update user
  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    await _firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(userId)
        .update(data);
  }

  // Get all leaders
  Future<List<UserModel>> getLeaders() async {
    try {
      print('🔍 FIRESTORE: Fetching leaders...'); // ✅ DEBUG

      final snapshot = await _firestore
          .collection(FirebaseConstants.usersCollection)
          .where('role', isEqualTo: 'leader')
      // .orderBy('followersCount', descending: true)  // ← COMMENTED OUT (causes index error)
          .get();

      print('🔍 FIRESTORE: Found ${snapshot.docs.length} leader documents'); // ✅ DEBUG

      final leaders = snapshot.docs.map((doc) {
        final data = doc.data();
        print('🔍 FIRESTORE: Leader name: ${data['name']}, role: ${data['role']}'); // ✅ DEBUG
        return UserModel.fromFirestore(doc);
      }).toList();

      print('🔍 FIRESTORE: Returning ${leaders.length} leaders'); // ✅ DEBUG
      return leaders;
    } catch (e) {
      print('❌ FIRESTORE ERROR: $e'); // ✅ DEBUG
      return [];
    }
  }



  // ============ POSTS ============

  // Create post
  Future<String> createPost(PostModel post) async {
    final docRef = await _firestore
        .collection(FirebaseConstants.postsCollection)
        .add(post.toFirestore());
    return docRef.id;
  }

  // Get all posts (Explore feed)
  Stream<List<PostModel>> getPostsStream({int limit = 20}) {
    return _firestore
        .collection(FirebaseConstants.postsCollection)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => PostModel.fromFirestore(doc))
        .toList());
  }

  // Get posts by leader ID
  Stream<List<PostModel>> getLeaderPostsStream(String leaderId) {
    return _firestore
        .collection(FirebaseConstants.postsCollection)
        .where('leaderId', isEqualTo: leaderId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => PostModel.fromFirestore(doc))
        .toList());
  }

  // Get posts from followed leaders
  Stream<List<PostModel>> getFollowingPostsStream(List<String> leaderIds) {
    if (leaderIds.isEmpty) {
      return Stream.value([]);
    }

    return _firestore
        .collection(FirebaseConstants.postsCollection)
        .where('leaderId', whereIn: leaderIds)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => PostModel.fromFirestore(doc))
        .toList());
  }

  // Like/Unlike post
  Future<void> togglePostLike(String postId, String userId, String userName) async {
    final postRef = _firestore
        .collection(FirebaseConstants.postsCollection)
        .doc(postId);

    final doc = await postRef.get();
    final post = PostModel.fromFirestore(doc);
    final isCurrentlyLiked = post.likes.contains(userId);

    if (isCurrentlyLiked) {
      // Unlike
      await postRef.update({
        'likes': FieldValue.arrayRemove([userId]),
      });
    } else {
      // Like
      await postRef.update({
        'likes': FieldValue.arrayUnion([userId]),
      });

      // ✅ UPDATED: Create notification in user's subcollection
      if (userId != post.leaderId) {
        print('🔔 Creating post like notification for leader: ${post.leaderId}');

        await _firestore
            .collection('users')
            .doc(post.leaderId)
            .collection('notifications')
            .add({
          'type': 'post_like',
          'actorId': userId,
          'actorName': userName,
          'postId': postId,
          'message': '$userName liked your post',
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        });

        print('✅ Post like notification created');
      }
    }
  }


  // Delete post
  Future<void> deletePost(String postId) async {
    await _firestore
        .collection(FirebaseConstants.postsCollection)
        .doc(postId)
        .delete();
  }


  // ✅ Get single post
  Future<PostModel?> getPost(String postId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseConstants.postsCollection)
          .doc(postId)
          .get();

      if (doc.exists) {
        return PostModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting post: $e');
      return null;
    }
  }


// ============ REELS ============

// Create reel
  Future<String> createReel(ReelModel reel) async {
    try {
      print('🎬 FIRESTORE: Creating reel...');
      print('   Leader: ${reel.leaderName} (${reel.leaderId})');
      print('   Video URL: ${reel.videoUrl}');
      print('   Caption: ${reel.caption}');

      final docRef = await _firestore
          .collection(FirebaseConstants.reelsCollection)
          .add({
        'leaderId': reel.leaderId,
        'leaderName': reel.leaderName,
        'leaderPhotoUrl': reel.leaderPhotoUrl,
        'videoUrl': reel.videoUrl,
        'caption': reel.caption,
        'likes': reel.likes,
        'commentsCount': 0,
        'createdAt': FieldValue.serverTimestamp(), // ✅ Use server timestamp
      });

      print('✅ FIRESTORE: Reel created with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ FIRESTORE ERROR creating reel: $e');
      rethrow;
    }
  }

  // Get all reels
  Stream<List<ReelModel>> getReelsStream({int limit = 10}) {
    return _firestore
        .collection(FirebaseConstants.reelsCollection)
    // ❌ REMOVED: .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      print('📊 FIRESTORE: Fetched ${snapshot.docs.length} reels');

      if (snapshot.docs.isEmpty) {
        print('⚠️ FIRESTORE: No reels found!');
      }

      final reels = snapshot.docs.map((doc) {
        try {
          final reel = ReelModel.fromFirestore(doc);
          print('   ✅ Reel: ${reel.leaderName} - ${reel.videoUrl.substring(0, 50)}...');
          return reel;
        } catch (e) {
          print('❌ Error parsing reel ${doc.id}: $e');
          rethrow;
        }
      }).toList();

      // ✅ Sort in memory (works without index)
      reels.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      print('📊 Returning ${reels.length} reels');
      return reels;
    });
  }


// ✅ NEW: Get reels by specific leader
  Stream<List<ReelModel>> getLeaderReelsStream(String leaderId) {
    print('🔍 FIRESTORE: Starting getLeaderReelsStream for leader: $leaderId');

    return _firestore
        .collection(FirebaseConstants.reelsCollection)
        .where('leaderId', isEqualTo: leaderId)
        .snapshots()
        .map((snapshot) {
      print('═══════════════════════════════════════');
      print('📊 FIRESTORE: Leader Reels Query Result');
      print('   Leader ID: $leaderId');
      print('   Documents found: ${snapshot.docs.length}');
      print('═══════════════════════════════════════');

      if (snapshot.docs.isEmpty) {
        print('⚠️ FIRESTORE: No reels found for this leader!');
        return <ReelModel>[];
      }

      final reels = snapshot.docs.map((doc) {
        try {
          final reel = ReelModel.fromFirestore(doc);
          print('   ✅ Reel ${doc.id}: ${reel.caption ?? "(no caption)"}');
          return reel;
        } catch (e) {
          print('❌ Error parsing reel ${doc.id}: $e');
          rethrow;
        }
      }).toList();

      // Sort by newest first
      reels.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      print('📊 Returning ${reels.length} reels for leader $leaderId');
      print('═══════════════════════════════════════');

      return reels;
    });
  }


// Like/Unlike reel
  Future<void> toggleReelLike(String reelId, String userId) async {
    try {
      final reelRef = _firestore
          .collection(FirebaseConstants.reelsCollection)
          .doc(reelId);

      final doc = await reelRef.get();

      if (!doc.exists) {
        print('❌ Reel $reelId does not exist');
        return;
      }

      final reel = ReelModel.fromFirestore(doc);

      if (reel.likes.contains(userId)) {
        // Unlike
        await reelRef.update({
          'likes': FieldValue.arrayRemove([userId]),
        });
        print('💔 User $userId unliked reel $reelId');
      } else {
        // Like
        await reelRef.update({
          'likes': FieldValue.arrayUnion([userId]),
        });
        print('❤️ User $userId liked reel $reelId');
      }
    } catch (e) {
      print('❌ Error toggling reel like: $e');
      rethrow;
    }
  }


  // ✅ NEW: Toggle reel like WITH notification
  Future<void> toggleReelLikeWithNotification(
      String reelId,
      String userId,
      String userName,
      ) async {
    try {
      final reelRef = _firestore
          .collection(FirebaseConstants.reelsCollection)
          .doc(reelId);

      final doc = await reelRef.get();

      if (!doc.exists) {
        print('❌ Reel $reelId does not exist');
        return;
      }

      final reel = ReelModel.fromFirestore(doc);
      final isCurrentlyLiked = reel.likes.contains(userId);

      if (isCurrentlyLiked) {
        // Unlike
        await reelRef.update({
          'likes': FieldValue.arrayRemove([userId]),
        });
        print('💔 User $userId unliked reel $reelId');
      } else {
        // Like
        await reelRef.update({
          'likes': FieldValue.arrayUnion([userId]),
        });
        print('❤️ User $userId liked reel $reelId');

        // ✅ UPDATED: Create notification in user's subcollection
        if (userId != reel.leaderId) {
          print('🔔 Creating reel like notification for leader: ${reel.leaderId}');

          await _firestore
              .collection('users')
              .doc(reel.leaderId)
              .collection('notifications')
              .add({
            'type': 'reel_like',
            'actorId': userId,
            'actorName': userName,
            'reelId': reelId,
            'message': '$userName liked your reel',
            'isRead': false,
            'createdAt': FieldValue.serverTimestamp(),
          });

          print('✅ Reel like notification created');
        }
      }
    } catch (e) {
      print('❌ Error toggling reel like: $e');
      rethrow;
    }
  }



  // ============ FOLLOWS ============

  // Follow leader
  Future<void> followLeader(String worshiperId, String leaderId) async {
    final followDoc = _firestore
        .collection(FirebaseConstants.followsCollection)
        .doc('${worshiperId}_$leaderId');

    final follow = FollowModel(
      id: followDoc.id,
      worshiperId: worshiperId,
      leaderId: leaderId,
      createdAt: DateTime.now(),
    );

    await followDoc.set(follow.toFirestore());

    // Update counts
    await Future.wait([
      _firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(worshiperId)
          .update({'followingCount': FieldValue.increment(1)}),
      _firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(leaderId)
          .update({'followersCount': FieldValue.increment(1)}),
    ]);
  }

  // Unfollow leader
  Future<void> unfollowLeader(String worshiperId, String leaderId) async {
    await _firestore
        .collection(FirebaseConstants.followsCollection)
        .doc('${worshiperId}_$leaderId')
        .delete();

    // Update counts
    await Future.wait([
      _firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(worshiperId)
          .update({'followingCount': FieldValue.increment(-1)}),
      _firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(leaderId)
          .update({'followersCount': FieldValue.increment(-1)}),
    ]);
  }

  // Check if following
  Future<bool> isFollowing(String worshiperId, String leaderId) async {
    final doc = await _firestore
        .collection(FirebaseConstants.followsCollection)
        .doc('${worshiperId}_$leaderId')
        .get();

    return doc.exists;
  }

  // Get followed leaders IDs
  Future<List<String>> getFollowedLeaderIds(String worshiperId) async {
    final snapshot = await _firestore
        .collection(FirebaseConstants.followsCollection)
        .where('worshiperId', isEqualTo: worshiperId)
        .get();

    return snapshot.docs.map((doc) => doc.data()['leaderId'] as String).toList();
  }

  // Get followers
  Future<List<UserModel>> getFollowers(String leaderId) async {
    final snapshot = await _firestore
        .collection(FirebaseConstants.followsCollection)
        .where('leaderId', isEqualTo: leaderId)
        .get();

    final worshiperIds = snapshot.docs
        .map((doc) => doc.data()['worshiperId'] as String)
        .toList();

    if (worshiperIds.isEmpty) return [];

    final usersSnapshot = await _firestore
        .collection(FirebaseConstants.usersCollection)
        .where(FieldPath.documentId, whereIn: worshiperIds)
        .get();

    return usersSnapshot.docs
        .map((doc) => UserModel.fromFirestore(doc))
        .toList();
  }

  // ============ MESSAGES ============

  // Get or create chat ID
  String getChatId(String userId1, String userId2) {
    final sortedIds = [userId1, userId2]..sort();
    return '${sortedIds[0]}_${sortedIds[1]}';
  }

  // Send message
  Future<void> sendMessage(MessageModel message) async {
    await _firestore
        .collection(FirebaseConstants.chatsCollection)
        .doc(message.chatId)
        .collection(FirebaseConstants.messagesCollection)
        .add(message.toFirestore());

    // Update chat metadata
    await _firestore
        .collection(FirebaseConstants.chatsCollection)
        .doc(message.chatId)
        .set({
      'participants': [message.senderId, message.receiverId],
      'lastMessage': message.text,
      'lastMessageTime': Timestamp.fromDate(message.timestamp),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }


  // Get messages stream
  Stream<List<MessageModel>> getMessagesStream(String chatId) {
    return _firestore
        .collection(FirebaseConstants.chatsCollection)
        .doc(chatId)
        .collection(FirebaseConstants.messagesCollection)
        .orderBy('timestamp', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => MessageModel.fromFirestore(doc))
        .toList());
  }

  // Get user chats
  Stream<List<Map<String, dynamic>>> getUserChatsStream(String userId) {
    return _firestore
        .collection(FirebaseConstants.chatsCollection)
        .where('participants', arrayContains: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => {
      'chatId': doc.id,
      ...doc.data(),
    })
        .toList());
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String chatId, String userId) async {
    final snapshot = await _firestore
        .collection(FirebaseConstants.chatsCollection)
        .doc(chatId)
        .collection(FirebaseConstants.messagesCollection)
        .where('receiverId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _firestore.batch();
    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }


  // ============ SAVED ITEMS ============

// Save post
  Future<void> savePost(String userId, String postId) async {
    try {
      print('💾 Saving post $postId for user $userId');

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('saved_items')
          .doc(postId)
          .set({
        'itemId': postId,
        'itemType': 'post',
        'savedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Post saved');
    } catch (e) {
      print('❌ Error saving post: $e');
      rethrow;
    }
  }

// Unsave post
  Future<void> unsavePost(String userId, String postId) async {
    try {
      print('🗑️ Unsaving post $postId for user $userId');

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('saved_items')
          .doc(postId)
          .delete();

      print('✅ Post unsaved');
    } catch (e) {
      print('❌ Error unsaving post: $e');
      rethrow;
    }
  }

// Check if post is saved
  Future<bool> isPostSaved(String userId, String postId) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('saved_items')
          .doc(postId)
          .get();

      return doc.exists;
    } catch (e) {
      print('❌ Error checking if post is saved: $e');
      return false;
    }
  }

// Get saved posts stream
  Stream<List<String>> getSavedPostsStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('saved_items')
        .where('itemType', isEqualTo: 'post')
        .orderBy('savedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => doc.data()['itemId'] as String).toList();
    });
  }

// Save reel
  Future<void> saveReel(String userId, String reelId) async {
    try {
      print('💾 Saving reel $reelId for user $userId');

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('saved_items')
          .doc(reelId)
          .set({
        'itemId': reelId,
        'itemType': 'reel',
        'savedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Reel saved');
    } catch (e) {
      print('❌ Error saving reel: $e');
      rethrow;
    }
  }

// Unsave reel
  Future<void> unsaveReel(String userId, String reelId) async {
    try {
      print('🗑️ Unsaving reel $reelId for user $userId');

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('saved_items')
          .doc(reelId)
          .delete();

      print('✅ Reel unsaved');
    } catch (e) {
      print('❌ Error unsaving reel: $e');
      rethrow;
    }
  }

// Check if reel is saved
  Future<bool> isReelSaved(String userId, String reelId) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('saved_items')
          .doc(reelId)
          .get();

      return doc.exists;
    } catch (e) {
      print('❌ Error checking if reel is saved: $e');
      return false;
    }
  }

// Get saved reels stream
  Stream<List<String>> getSavedReelsStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('saved_items')
        .where('itemType', isEqualTo: 'reel')
        .orderBy('savedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => doc.data()['itemId'] as String).toList();
    });
  }


}
