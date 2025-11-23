import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'story_model.freezed.dart';
part 'story_model.g.dart';

class TimestampConverter implements JsonConverter<DateTime, Timestamp> {
  const TimestampConverter();

  @override
  DateTime fromJson(Timestamp timestamp) => timestamp.toDate();

  @override
  Timestamp toJson(DateTime date) => Timestamp.fromDate(date);
}

@freezed
sealed class StoryModel with _$StoryModel {
  const StoryModel._();

  const factory StoryModel({
    required String storyId,
    required String userId,
    required String userName,
    String? userPhotoUrl,
    required String mediaUrl,
    required String mediaType, // 'image' or 'video'
    @TimestampConverter() required DateTime createdAt,
    required List<String> viewedBy,
  }) = _StoryModel;

  factory StoryModel.fromJson(Map<String, dynamic> json) =>
      _$StoryModelFromJson(json);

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

  bool get isExpired {
    return DateTime.now().difference(createdAt).inHours >= 24;
  }

  bool isViewedBy(String userId) {
    return viewedBy.contains(userId);
  }

  Map<String, dynamic> toMap() => toJson();
}

@freezed
sealed class UserStories with _$UserStories {
  const UserStories._();

  const factory UserStories({
    required String userId,
    required String userName,
    String? userPhotoUrl,
    required List<StoryModel> stories,
  }) = _UserStories;

  bool hasUnviewedStories(String currentUserId) {
    return stories.any((story) => !story.isViewedBy(currentUserId));
  }

  StoryModel get latestStory {
    return stories.reduce((a, b) => a.createdAt.isAfter(b.createdAt) ? a : b);
  }
}
