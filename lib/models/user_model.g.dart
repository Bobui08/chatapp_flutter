// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserModelImpl _$$UserModelImplFromJson(Map<String, dynamic> json) =>
    _$UserModelImpl(
      uid: json['uid'] as String?,
      name: json['name'] as String?,
      email: json['email'] as String?,
      photoURL: json['photoURL'] as String?,
      isOnline: json['isOnline'] as bool?,
      lastSeen: const NullableTimestampConverter().fromJson(
        json['lastSeen'] as Timestamp?,
      ),
    );

Map<String, dynamic> _$$UserModelImplToJson(_$UserModelImpl instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'name': instance.name,
      'email': instance.email,
      'photoURL': instance.photoURL,
      'isOnline': instance.isOnline,
      'lastSeen': const NullableTimestampConverter().toJson(instance.lastSeen),
    };
