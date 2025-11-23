// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MessageModelImpl _$$MessageModelImplFromJson(Map<String, dynamic> json) =>
    _$MessageModelImpl(
      messageId: json['messageId'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      message: json['message'] as String,
      timestamp: const NullableTimestampConverter().fromJson(
        json['timestamp'] as Timestamp?,
      ),
      type: json['type'] as String,
      readBy: const ReadByConverter().fromJson(
        json['readBy'] as Map<String, dynamic>?,
      ),
      imageUrl: json['imageUrl'] as String?,
      imageUrls: (json['imageUrls'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      callType: json['callType'] as String?,
      callStatus: json['callStatus'] as String?,
      callDuration: (json['callDuration'] as num?)?.toInt(),
      audioUrl: json['audioUrl'] as String?,
      audioDuration: (json['audioDuration'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$MessageModelImplToJson(
  _$MessageModelImpl instance,
) => <String, dynamic>{
  'messageId': instance.messageId,
  'senderId': instance.senderId,
  'senderName': instance.senderName,
  'message': instance.message,
  'timestamp': const NullableTimestampConverter().toJson(instance.timestamp),
  'type': instance.type,
  'readBy': const ReadByConverter().toJson(instance.readBy),
  'imageUrl': instance.imageUrl,
  'imageUrls': instance.imageUrls,
  'callType': instance.callType,
  'callStatus': instance.callStatus,
  'callDuration': instance.callDuration,
  'audioUrl': instance.audioUrl,
  'audioDuration': instance.audioDuration,
};
