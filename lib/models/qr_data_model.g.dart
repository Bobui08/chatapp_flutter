// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'qr_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$QRDataModelImpl _$$QRDataModelImplFromJson(Map<String, dynamic> json) =>
    _$QRDataModelImpl(
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      photoURL: json['photoURL'] as String?,
      timestamp: (json['timestamp'] as num).toInt(),
    );

Map<String, dynamic> _$$QRDataModelImplToJson(_$QRDataModelImpl instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'userName': instance.userName,
      'photoURL': instance.photoURL,
      'timestamp': instance.timestamp,
    };
