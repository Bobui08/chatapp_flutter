// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MessageRequestModelImpl _$$MessageRequestModelImplFromJson(
  Map<String, dynamic> json,
) => _$MessageRequestModelImpl(
  id: json['id'] as String,
  senderId: json['senderId'] as String,
  receiverId: json['receiverId'] as String,
  senderName: json['senderName'] as String,
  senderEmail: json['senderEmail'] as String,
  status: json['status'] as String,
  createdAt: const TimestampConverter().fromJson(
    json['createdAt'] as Timestamp,
  ),
  photoURL: json['photoURL'] as String,
);

Map<String, dynamic> _$$MessageRequestModelImplToJson(
  _$MessageRequestModelImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'senderId': instance.senderId,
  'receiverId': instance.receiverId,
  'senderName': instance.senderName,
  'senderEmail': instance.senderEmail,
  'status': instance.status,
  'createdAt': const TimestampConverter().toJson(instance.createdAt),
  'photoURL': instance.photoURL,
};
