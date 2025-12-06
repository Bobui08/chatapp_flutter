// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ChatModelImpl _$$ChatModelImplFromJson(
  Map<String, dynamic> json,
) => _$ChatModelImpl(
  chatId: json['chatId'] as String,
  participants:
      (json['participants'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  lastMessage: json['lastMessage'] as String,
  lastSenderId: json['lastSenderId'] as String,
  lastMessageTime: const TimestampConverter().fromJson(
    json['lastMessageTime'] as Timestamp,
  ),
  unreadCount:
      (json['unreadCount'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      const {},
  deletedBy:
      (json['deletedBy'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  deletedAt: json['deletedAt'] as Map<String, dynamic>? ?? const {},
  isGroup: json['isGroup'] as bool? ?? false,
  groupName: json['groupName'] as String?,
  groupPhoto: json['groupPhoto'] as String?,
  admins:
      (json['admins'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
);

Map<String, dynamic> _$$ChatModelImplToJson(_$ChatModelImpl instance) =>
    <String, dynamic>{
      'chatId': instance.chatId,
      'participants': instance.participants,
      'lastMessage': instance.lastMessage,
      'lastSenderId': instance.lastSenderId,
      'lastMessageTime': const TimestampConverter().toJson(
        instance.lastMessageTime,
      ),
      'unreadCount': instance.unreadCount,
      'deletedBy': instance.deletedBy,
      'deletedAt': instance.deletedAt,
      'isGroup': instance.isGroup,
      'groupName': instance.groupName,
      'groupPhoto': instance.groupPhoto,
      'admins': instance.admins,
    };
