import 'package:cloud_firestore/cloud_firestore.dart';

class StoryModel {
  final String storyId;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final String mediaUrl;
  final String mediaType; // 'image' or 'video'
  final DateTime createdAt;
  final List<String> viewedBy;

  StoryModel({
    required this.storyId,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.mediaUrl,
    required this.mediaType,
    required this.createdAt,
    required this.viewedBy,
  });

  factory StoryModel.fromMap(Map<String, dynamic> data, String documentId) {
    return StoryModel(
      storyId: documentId,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userPhotoUrl: data['userPhotoUrl'],
      mediaUrl: data['mediaUrl'] ?? '',
      mediaType: data['mediaType'] ?? 'image',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      viewedBy: List<String>.from(data['viewedBy'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'mediaUrl': mediaUrl,
      'mediaType': mediaType,
      'createdAt': Timestamp.fromDate(createdAt),
      'viewedBy': viewedBy,
    };
  }

  // Check if story is expired (older than 24 hours)
  bool get isExpired {
    return DateTime.now().difference(createdAt).inHours >= 24;
  }

  // Check if current user has viewed this story
  bool isViewedBy(String userId) {
    return viewedBy.contains(userId);
  }

  StoryModel copyWith({
    String? storyId,
    String? userId,
    String? userName,
    String? userPhotoUrl,
    String? mediaUrl,
    String? mediaType,
    DateTime? createdAt,
    List<String>? viewedBy,
  }) {
    return StoryModel(
      storyId: storyId ?? this.storyId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userPhotoUrl: userPhotoUrl ?? this.userPhotoUrl,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaType: mediaType ?? this.mediaType,
      createdAt: createdAt ?? this.createdAt,
      viewedBy: viewedBy ?? this.viewedBy,
    );
  }
}

// Grouped stories by user
class UserStories {
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final List<StoryModel> stories;

  UserStories({
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.stories,
  });

  // Check if user has any unviewed stories
  bool hasUnviewedStories(String currentUserId) {
    return stories.any((story) => !story.isViewedBy(currentUserId));
  }

  // Get the latest story
  StoryModel get latestStory {
    return stories.reduce((a, b) => a.createdAt.isAfter(b.createdAt) ? a : b);
  }
}
