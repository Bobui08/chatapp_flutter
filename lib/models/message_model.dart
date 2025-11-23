import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'message_model.freezed.dart';
part 'message_model.g.dart';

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

class ReadByConverter
    implements JsonConverter<Map<String, DateTime>?, Map<String, dynamic>?> {
  const ReadByConverter();

  @override
  Map<String, DateTime>? fromJson(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) return null;
    return json.map((key, value) {
      if (value is Timestamp) {
        return MapEntry(key, value.toDate());
      }
      return MapEntry(key, DateTime.now());
    });
  }

  @override
  Map<String, dynamic>? toJson(Map<String, DateTime>? object) {
    if (object == null) return null;
    return object.map((key, value) => MapEntry(key, Timestamp.fromDate(value)));
  }
}

@freezed
sealed class MessageModel with _$MessageModel {
  const MessageModel._();

  const factory MessageModel({
    required String messageId,
    required String senderId,
    required String senderName,
    required String message,
    @NullableTimestampConverter() DateTime? timestamp,
    required String type,
    @ReadByConverter() Map<String, DateTime>? readBy,
    String? imageUrl,
    List<String>? imageUrls, // multiple images
    String? callType,
    String? callStatus,
    int? callDuration,
    String? audioUrl,
    int? audioDuration,
  }) = _MessageModel;

  factory MessageModel.fromJson(Map<String, dynamic> json) =>
      _$MessageModelFromJson(json);

  factory MessageModel.fromMap(Map<String, dynamic> data) =>
      MessageModel.fromJson(data);

  Map<String, dynamic> toMap() => toJson();
}
