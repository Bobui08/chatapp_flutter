// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_history_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

CallHistoryModel _$CallHistoryModelFromJson(Map<String, dynamic> json) {
  return _CallHistoryModel.fromJson(json);
}

/// @nodoc
mixin _$CallHistoryModel {
  String get messageId => throw _privateConstructorUsedError;
  String get chatId => throw _privateConstructorUsedError;
  String get senderId => throw _privateConstructorUsedError;
  String get senderName => throw _privateConstructorUsedError;
  @NullableTimestampConverter()
  DateTime? get timestamp => throw _privateConstructorUsedError;
  String get callType =>
      throw _privateConstructorUsedError; // 'video' or 'audio'
  String get callStatus =>
      throw _privateConstructorUsedError; // 'answered', 'cancelled', 'missed'
  int get callDuration =>
      throw _privateConstructorUsedError; // Duration in seconds
  String? get otherUserId => throw _privateConstructorUsedError;
  String? get otherUserName => throw _privateConstructorUsedError;
  String? get otherUserPhotoUrl => throw _privateConstructorUsedError;
  bool get isOutgoing => throw _privateConstructorUsedError;

  /// Serializes this CallHistoryModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CallHistoryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CallHistoryModelCopyWith<CallHistoryModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CallHistoryModelCopyWith<$Res> {
  factory $CallHistoryModelCopyWith(
    CallHistoryModel value,
    $Res Function(CallHistoryModel) then,
  ) = _$CallHistoryModelCopyWithImpl<$Res, CallHistoryModel>;
  @useResult
  $Res call({
    String messageId,
    String chatId,
    String senderId,
    String senderName,
    @NullableTimestampConverter() DateTime? timestamp,
    String callType,
    String callStatus,
    int callDuration,
    String? otherUserId,
    String? otherUserName,
    String? otherUserPhotoUrl,
    bool isOutgoing,
  });
}

/// @nodoc
class _$CallHistoryModelCopyWithImpl<$Res, $Val extends CallHistoryModel>
    implements $CallHistoryModelCopyWith<$Res> {
  _$CallHistoryModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CallHistoryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? messageId = null,
    Object? chatId = null,
    Object? senderId = null,
    Object? senderName = null,
    Object? timestamp = freezed,
    Object? callType = null,
    Object? callStatus = null,
    Object? callDuration = null,
    Object? otherUserId = freezed,
    Object? otherUserName = freezed,
    Object? otherUserPhotoUrl = freezed,
    Object? isOutgoing = null,
  }) {
    return _then(
      _value.copyWith(
            messageId: null == messageId
                ? _value.messageId
                : messageId // ignore: cast_nullable_to_non_nullable
                      as String,
            chatId: null == chatId
                ? _value.chatId
                : chatId // ignore: cast_nullable_to_non_nullable
                      as String,
            senderId: null == senderId
                ? _value.senderId
                : senderId // ignore: cast_nullable_to_non_nullable
                      as String,
            senderName: null == senderName
                ? _value.senderName
                : senderName // ignore: cast_nullable_to_non_nullable
                      as String,
            timestamp: freezed == timestamp
                ? _value.timestamp
                : timestamp // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            callType: null == callType
                ? _value.callType
                : callType // ignore: cast_nullable_to_non_nullable
                      as String,
            callStatus: null == callStatus
                ? _value.callStatus
                : callStatus // ignore: cast_nullable_to_non_nullable
                      as String,
            callDuration: null == callDuration
                ? _value.callDuration
                : callDuration // ignore: cast_nullable_to_non_nullable
                      as int,
            otherUserId: freezed == otherUserId
                ? _value.otherUserId
                : otherUserId // ignore: cast_nullable_to_non_nullable
                      as String?,
            otherUserName: freezed == otherUserName
                ? _value.otherUserName
                : otherUserName // ignore: cast_nullable_to_non_nullable
                      as String?,
            otherUserPhotoUrl: freezed == otherUserPhotoUrl
                ? _value.otherUserPhotoUrl
                : otherUserPhotoUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
            isOutgoing: null == isOutgoing
                ? _value.isOutgoing
                : isOutgoing // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CallHistoryModelImplCopyWith<$Res>
    implements $CallHistoryModelCopyWith<$Res> {
  factory _$$CallHistoryModelImplCopyWith(
    _$CallHistoryModelImpl value,
    $Res Function(_$CallHistoryModelImpl) then,
  ) = __$$CallHistoryModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String messageId,
    String chatId,
    String senderId,
    String senderName,
    @NullableTimestampConverter() DateTime? timestamp,
    String callType,
    String callStatus,
    int callDuration,
    String? otherUserId,
    String? otherUserName,
    String? otherUserPhotoUrl,
    bool isOutgoing,
  });
}

/// @nodoc
class __$$CallHistoryModelImplCopyWithImpl<$Res>
    extends _$CallHistoryModelCopyWithImpl<$Res, _$CallHistoryModelImpl>
    implements _$$CallHistoryModelImplCopyWith<$Res> {
  __$$CallHistoryModelImplCopyWithImpl(
    _$CallHistoryModelImpl _value,
    $Res Function(_$CallHistoryModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CallHistoryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? messageId = null,
    Object? chatId = null,
    Object? senderId = null,
    Object? senderName = null,
    Object? timestamp = freezed,
    Object? callType = null,
    Object? callStatus = null,
    Object? callDuration = null,
    Object? otherUserId = freezed,
    Object? otherUserName = freezed,
    Object? otherUserPhotoUrl = freezed,
    Object? isOutgoing = null,
  }) {
    return _then(
      _$CallHistoryModelImpl(
        messageId: null == messageId
            ? _value.messageId
            : messageId // ignore: cast_nullable_to_non_nullable
                  as String,
        chatId: null == chatId
            ? _value.chatId
            : chatId // ignore: cast_nullable_to_non_nullable
                  as String,
        senderId: null == senderId
            ? _value.senderId
            : senderId // ignore: cast_nullable_to_non_nullable
                  as String,
        senderName: null == senderName
            ? _value.senderName
            : senderName // ignore: cast_nullable_to_non_nullable
                  as String,
        timestamp: freezed == timestamp
            ? _value.timestamp
            : timestamp // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        callType: null == callType
            ? _value.callType
            : callType // ignore: cast_nullable_to_non_nullable
                  as String,
        callStatus: null == callStatus
            ? _value.callStatus
            : callStatus // ignore: cast_nullable_to_non_nullable
                  as String,
        callDuration: null == callDuration
            ? _value.callDuration
            : callDuration // ignore: cast_nullable_to_non_nullable
                  as int,
        otherUserId: freezed == otherUserId
            ? _value.otherUserId
            : otherUserId // ignore: cast_nullable_to_non_nullable
                  as String?,
        otherUserName: freezed == otherUserName
            ? _value.otherUserName
            : otherUserName // ignore: cast_nullable_to_non_nullable
                  as String?,
        otherUserPhotoUrl: freezed == otherUserPhotoUrl
            ? _value.otherUserPhotoUrl
            : otherUserPhotoUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        isOutgoing: null == isOutgoing
            ? _value.isOutgoing
            : isOutgoing // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$CallHistoryModelImpl extends _CallHistoryModel {
  const _$CallHistoryModelImpl({
    required this.messageId,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    @NullableTimestampConverter() this.timestamp,
    required this.callType,
    required this.callStatus,
    required this.callDuration,
    this.otherUserId,
    this.otherUserName,
    this.otherUserPhotoUrl,
    required this.isOutgoing,
  }) : super._();

  factory _$CallHistoryModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$CallHistoryModelImplFromJson(json);

  @override
  final String messageId;
  @override
  final String chatId;
  @override
  final String senderId;
  @override
  final String senderName;
  @override
  @NullableTimestampConverter()
  final DateTime? timestamp;
  @override
  final String callType;
  // 'video' or 'audio'
  @override
  final String callStatus;
  // 'answered', 'cancelled', 'missed'
  @override
  final int callDuration;
  // Duration in seconds
  @override
  final String? otherUserId;
  @override
  final String? otherUserName;
  @override
  final String? otherUserPhotoUrl;
  @override
  final bool isOutgoing;

  @override
  String toString() {
    return 'CallHistoryModel(messageId: $messageId, chatId: $chatId, senderId: $senderId, senderName: $senderName, timestamp: $timestamp, callType: $callType, callStatus: $callStatus, callDuration: $callDuration, otherUserId: $otherUserId, otherUserName: $otherUserName, otherUserPhotoUrl: $otherUserPhotoUrl, isOutgoing: $isOutgoing)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CallHistoryModelImpl &&
            (identical(other.messageId, messageId) ||
                other.messageId == messageId) &&
            (identical(other.chatId, chatId) || other.chatId == chatId) &&
            (identical(other.senderId, senderId) ||
                other.senderId == senderId) &&
            (identical(other.senderName, senderName) ||
                other.senderName == senderName) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.callType, callType) ||
                other.callType == callType) &&
            (identical(other.callStatus, callStatus) ||
                other.callStatus == callStatus) &&
            (identical(other.callDuration, callDuration) ||
                other.callDuration == callDuration) &&
            (identical(other.otherUserId, otherUserId) ||
                other.otherUserId == otherUserId) &&
            (identical(other.otherUserName, otherUserName) ||
                other.otherUserName == otherUserName) &&
            (identical(other.otherUserPhotoUrl, otherUserPhotoUrl) ||
                other.otherUserPhotoUrl == otherUserPhotoUrl) &&
            (identical(other.isOutgoing, isOutgoing) ||
                other.isOutgoing == isOutgoing));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    messageId,
    chatId,
    senderId,
    senderName,
    timestamp,
    callType,
    callStatus,
    callDuration,
    otherUserId,
    otherUserName,
    otherUserPhotoUrl,
    isOutgoing,
  );

  /// Create a copy of CallHistoryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CallHistoryModelImplCopyWith<_$CallHistoryModelImpl> get copyWith =>
      __$$CallHistoryModelImplCopyWithImpl<_$CallHistoryModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$CallHistoryModelImplToJson(this);
  }
}

abstract class _CallHistoryModel extends CallHistoryModel {
  const factory _CallHistoryModel({
    required final String messageId,
    required final String chatId,
    required final String senderId,
    required final String senderName,
    @NullableTimestampConverter() final DateTime? timestamp,
    required final String callType,
    required final String callStatus,
    required final int callDuration,
    final String? otherUserId,
    final String? otherUserName,
    final String? otherUserPhotoUrl,
    required final bool isOutgoing,
  }) = _$CallHistoryModelImpl;
  const _CallHistoryModel._() : super._();

  factory _CallHistoryModel.fromJson(Map<String, dynamic> json) =
      _$CallHistoryModelImpl.fromJson;

  @override
  String get messageId;
  @override
  String get chatId;
  @override
  String get senderId;
  @override
  String get senderName;
  @override
  @NullableTimestampConverter()
  DateTime? get timestamp;
  @override
  String get callType; // 'video' or 'audio'
  @override
  String get callStatus; // 'answered', 'cancelled', 'missed'
  @override
  int get callDuration; // Duration in seconds
  @override
  String? get otherUserId;
  @override
  String? get otherUserName;
  @override
  String? get otherUserPhotoUrl;
  @override
  bool get isOutgoing;

  /// Create a copy of CallHistoryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CallHistoryModelImplCopyWith<_$CallHistoryModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
