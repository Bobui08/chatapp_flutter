// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_list_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserListTileStateImpl _$$UserListTileStateImplFromJson(
  Map<String, dynamic> json,
) => _$UserListTileStateImpl(
  isLoading: json['isLoading'] as bool? ?? false,
  requestStatus: json['requestStatus'] as String?,
  areFriends: json['areFriends'] as bool? ?? false,
  isRequestSender: json['isRequestSender'] as bool? ?? false,
  pendingRequestId: json['pendingRequestId'] as String?,
);

Map<String, dynamic> _$$UserListTileStateImplToJson(
  _$UserListTileStateImpl instance,
) => <String, dynamic>{
  'isLoading': instance.isLoading,
  'requestStatus': instance.requestStatus,
  'areFriends': instance.areFriends,
  'isRequestSender': instance.isRequestSender,
  'pendingRequestId': instance.pendingRequestId,
};
