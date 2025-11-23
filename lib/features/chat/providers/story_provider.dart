import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:chatapp_flutter/models/story_model.dart';

part 'story_provider.g.dart';

/// Provider to get all stories grouped by user
@riverpod
Stream<List<UserStories>> stories(StoriesRef ref) {
  final currentUserId = FirebaseAuth.instance.currentUser?.uid;

  if (currentUserId == null) {
    return Stream.value([]);
  }

  return FirebaseFirestore.instance
      .collection('stories')
      .where(
        'createdAt',
        isGreaterThan: DateTime.now().subtract(const Duration(hours: 24)),
      )
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) {
        // Group stories by userId
        final Map<String, List<StoryModel>> groupedStories = {};

        for (var doc in snapshot.docs) {
          final story = StoryModel.fromMap(doc.data(), doc.id);

          // Only include non-expired stories
          if (!story.isExpired) {
            if (!groupedStories.containsKey(story.userId)) {
              groupedStories[story.userId] = [];
            }
            groupedStories[story.userId]!.add(story);
          }
        }

        // Convert to UserStories list
        final List<UserStories> userStoriesList = groupedStories.entries.map((
          entry,
        ) {
          final stories = entry.value;
          stories.sort((a, b) => b.createdAt.compareTo(a.createdAt));

          return UserStories(
            userId: entry.key,
            userName: stories.first.userName,
            userPhotoUrl: stories.first.userPhotoUrl,
            stories: stories,
          );
        }).toList();

        // Sort: unviewed stories first, then by latest story time
        userStoriesList.sort((a, b) {
          final aHasUnviewed = a.hasUnviewedStories(currentUserId);
          final bHasUnviewed = b.hasUnviewedStories(currentUserId);

          if (aHasUnviewed && !bHasUnviewed) return -1;
          if (!aHasUnviewed && bHasUnviewed) return 1;

          return b.latestStory.createdAt.compareTo(a.latestStory.createdAt);
        });

        return userStoriesList;
      });
}

/// Provider to get current user's stories
@riverpod
Stream<List<StoryModel>> myStories(MyStoriesRef ref) {
  final currentUserId = FirebaseAuth.instance.currentUser?.uid;

  if (currentUserId == null) {
    return Stream.value([]);
  }

  return FirebaseFirestore.instance
      .collection('stories')
      .where('userId', isEqualTo: currentUserId)
      .where(
        'createdAt',
        isGreaterThan: DateTime.now().subtract(const Duration(hours: 24)),
      )
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) {
        return snapshot.docs
            .map((doc) => StoryModel.fromMap(doc.data(), doc.id))
            .where((story) => !story.isExpired)
            .toList();
      });
}

/// Service class for story operations
class StoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Add a new story
  Future<void> addStory({
    required String mediaUrl,
    required String mediaType,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('User not logged in');

    // Get user data
    final userDoc = await _firestore
        .collection('users')
        .doc(currentUser.uid)
        .get();
    final userData = userDoc.data();

    final story = StoryModel(
      storyId: '',
      userId: currentUser.uid,
      userName: userData?['name'] ?? userData?['email'] ?? 'User',
      userPhotoUrl: userData?['photoURL'],
      mediaUrl: mediaUrl,
      mediaType: mediaType,
      createdAt: DateTime.now(),
      viewedBy: [],
    );

    await _firestore.collection('stories').add(story.toMap());
  }

  /// Mark story as viewed
  Future<void> markStoryAsViewed(String storyId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    await _firestore.collection('stories').doc(storyId).update({
      'viewedBy': FieldValue.arrayUnion([currentUser.uid]),
    });
  }

  /// Delete a story
  Future<void> deleteStory(String storyId) async {
    await _firestore.collection('stories').doc(storyId).delete();
  }

  /// Delete expired stories
  Future<void> cleanupExpiredStories() async {
    final expiredDate = DateTime.now().subtract(const Duration(hours: 24));

    final snapshot = await _firestore
        .collection('stories')
        .where('createdAt', isLessThan: expiredDate)
        .get();

    final batch = _firestore.batch();
    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}

@riverpod
StoryService storyService(StoryServiceRef ref) => StoryService();
