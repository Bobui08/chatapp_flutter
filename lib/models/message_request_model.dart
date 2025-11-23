import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'message_request_model.freezed.dart';
part 'message_request_model.g.dart';

class TimestampConverter implements JsonConverter<DateTime, Timestamp> {
  const TimestampConverter();

  @override
  DateTime fromJson(Timestamp timestamp) => timestamp.toDate();

  @override
  Timestamp toJson(DateTime date) => Timestamp.fromDate(date);
}

@freezed
sealed class MessageRequestModel with _$MessageRequestModel {
  const MessageRequestModel._();

  const factory MessageRequestModel({
    required String id,
    required String senderId,
    required String receiverId,
    required String senderName,
    required String senderEmail,
    required String status,
    @TimestampConverter() required DateTime createdAt,
    required String photoURL,
  }) = _MessageRequestModel;

  factory MessageRequestModel.fromJson(Map<String, dynamic> json) =>
      _$MessageRequestModelFromJson(json);

  factory MessageRequestModel.fromMap(Map<String, dynamic> map) {
    return MessageRequestModel.fromJson(map);
  }

  Map<String, dynamic> toMap() => toJson();
}
