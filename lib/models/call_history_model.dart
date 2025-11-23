import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'call_history_model.freezed.dart';
part 'call_history_model.g.dart';

class TimestampConverter implements JsonConverter<DateTime, Timestamp> {
  const TimestampConverter();

  @override
  DateTime fromJson(Timestamp timestamp) => timestamp.toDate();

  @override
  Timestamp toJson(DateTime date) => Timestamp.fromDate(date);
}

class NullableTimestampConverter
    implements JsonConverter<DateTime?, Timestamp?> {
  const NullableTimestampConverter();

  @override
  DateTime? fromJson(Timestamp? timestamp) => timestamp?.toDate();

  @override
  Timestamp? toJson(DateTime? date) =>
      date == null ? null : Timestamp.fromDate(date);
}

@freezed
sealed class CallHistoryModel with _$CallHistoryModel {
  const CallHistoryModel._();

  const factory CallHistoryModel({
    required String messageId,
    required String chatId,
    required String senderId,
    required String senderName,
    @NullableTimestampConverter() DateTime? timestamp,
    required String callType, // 'video' or 'audio'
    required String callStatus, // 'answered', 'cancelled', 'missed'
    required int callDuration, // Duration in seconds
    String? otherUserId,
    String? otherUserName,
    String? otherUserPhotoUrl,
    required bool isOutgoing,
  }) = _CallHistoryModel;

  factory CallHistoryModel.fromJson(Map<String, dynamic> json) =>
      _$CallHistoryModelFromJson(json);

  factory CallHistoryModel.fromMap(
    Map<String, dynamic> data,
    String currentUserId,
  ) {
    final senderId = data['senderId'] as String;
    return CallHistoryModel(
      messageId: data['messageId'],
      chatId: data['chatId'],
      senderId: senderId,
      senderName: data['senderName'],
      timestamp: data['timestamp'] != null
          ? (data['timestamp'] as Timestamp).toDate()
          : null,
      callType: data['callType'] ?? 'audio',
      callStatus: data['callStatus'] ?? 'answered',
      callDuration: data['callDuration'] ?? 0,
      isOutgoing: senderId == currentUserId,
    );
  }

  String get formattedDuration {
    if (callDuration == 0) return '0:00';
    final minutes = callDuration ~/ 60;
    final seconds = callDuration % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  bool get isMissed => callStatus == 'missed' || callStatus == 'cancelled';
  bool get isVideoCall => callType == 'video';
}
