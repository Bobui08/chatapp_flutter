import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_model.freezed.dart';
part 'chat_model.g.dart';

class TimestampConverter implements JsonConverter<DateTime, Timestamp> {
  const TimestampConverter();

  @override
  DateTime fromJson(Timestamp timestamp) => timestamp.toDate();

  @override
  Timestamp toJson(DateTime date) => Timestamp.fromDate(date);
}

@freezed
sealed class ChatModel with _$ChatModel {
  const ChatModel._();

  const factory ChatModel({
    required String chatId,
    @Default([]) List<String> participants,
    required String lastMessage,
    required String lastSenderId,
    @TimestampConverter() required DateTime lastMessageTime,
    @Default({}) Map<String, int> unreadCount,
    @Default([]) List<String> deletedBy,
    @Default({}) Map<String, dynamic> deletedAt,
    @Default(false) bool isGroup,
    String? groupName,
    String? groupPhoto,
    @Default([]) List<String> admins,
  }) = _ChatModel;

  factory ChatModel.fromJson(Map<String, dynamic> json) =>
      _$ChatModelFromJson(json);

  factory ChatModel.fromMap(Map<String, dynamic> data) {
    return ChatModel(
      chatId: data['chatId'],
      participants: List<String>.from(data['participants'] ?? []),
      lastMessage: data['lastMessage'],
      lastSenderId: data['lastSenderId'],
      lastMessageTime: data['lastMessageTime'] != null
          ? (data['lastMessageTime'] is Timestamp
                ? (data['lastMessageTime'] as Timestamp).toDate()
                : (data['lastMessageTime'] is String
                      ? DateTime.tryParse(data['lastMessageTime']) ??
                            DateTime.fromMillisecondsSinceEpoch(0)
                      : DateTime.fromMillisecondsSinceEpoch(0)))
          : DateTime.fromMillisecondsSinceEpoch(0),
      unreadCount: Map<String, int>.from(data['unreadCount'] ?? {}),
      deletedBy: List<String>.from(data['deletedBy'] ?? []),
      deletedAt: Map<String, dynamic>.from(data['deletedAt'] ?? {}),
      isGroup: data['isGroup'] ?? false,
      groupName: data['groupName'],
      groupPhoto: data['groupPhoto'],
      admins: List<String>.from(data['admins'] ?? []),
    );
  }

  bool isDeletedBy(String userId) {
    return deletedBy.contains(userId);
  }

  Map<String, dynamic> toMap() => toJson();
}
