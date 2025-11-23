// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'call_history_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CallHistoryModelImpl _$$CallHistoryModelImplFromJson(
  Map<String, dynamic> json,
) => _$CallHistoryModelImpl(
  messageId: json['messageId'] as String,
  chatId: json['chatId'] as String,
  senderId: json['senderId'] as String,
  senderName: json['senderName'] as String,
  timestamp: const NullableTimestampConverter().fromJson(
    json['timestamp'] as Timestamp?,
  ),
  callType: json['callType'] as String,
  callStatus: json['callStatus'] as String,
  callDuration: (json['callDuration'] as num).toInt(),
  otherUserId: json['otherUserId'] as String?,
  otherUserName: json['otherUserName'] as String?,
  otherUserPhotoUrl: json['otherUserPhotoUrl'] as String?,
  isOutgoing: json['isOutgoing'] as bool,
);

Map<String, dynamic> _$$CallHistoryModelImplToJson(
  _$CallHistoryModelImpl instance,
) => <String, dynamic>{
  'messageId': instance.messageId,
  'chatId': instance.chatId,
  'senderId': instance.senderId,
  'senderName': instance.senderName,
  'timestamp': const NullableTimestampConverter().toJson(instance.timestamp),
  'callType': instance.callType,
  'callStatus': instance.callStatus,
  'callDuration': instance.callDuration,
  'otherUserId': instance.otherUserId,
  'otherUserName': instance.otherUserName,
  'otherUserPhotoUrl': instance.otherUserPhotoUrl,
  'isOutgoing': instance.isOutgoing,
};
