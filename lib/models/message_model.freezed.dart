// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'message_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

MessageModel _$MessageModelFromJson(Map<String, dynamic> json) {
  return _MessageModel.fromJson(json);
}

/// @nodoc
mixin _$MessageModel {
  String get messageId => throw _privateConstructorUsedError;
  String get senderId => throw _privateConstructorUsedError;
  String get senderName => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;
  @NullableTimestampConverter()
  DateTime? get timestamp => throw _privateConstructorUsedError;
  String get type => throw _privateConstructorUsedError;
  @ReadByConverter()
  Map<String, DateTime>? get readBy => throw _privateConstructorUsedError;
  String? get imageUrl => throw _privateConstructorUsedError;
  List<String>? get imageUrls =>
      throw _privateConstructorUsedError; // multiple images
  String? get callType => throw _privateConstructorUsedError;
  String? get callStatus => throw _privateConstructorUsedError;
  int? get callDuration => throw _privateConstructorUsedError;
  String? get audioUrl => throw _privateConstructorUsedError;
  int? get audioDuration => throw _privateConstructorUsedError;

  /// Serializes this MessageModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MessageModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MessageModelCopyWith<MessageModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MessageModelCopyWith<$Res> {
  factory $MessageModelCopyWith(
    MessageModel value,
    $Res Function(MessageModel) then,
  ) = _$MessageModelCopyWithImpl<$Res, MessageModel>;
  @useResult
  $Res call({
    String messageId,
    String senderId,
    String senderName,
    String message,
    @NullableTimestampConverter() DateTime? timestamp,
    String type,
    @ReadByConverter() Map<String, DateTime>? readBy,
    String? imageUrl,
    List<String>? imageUrls,
    String? callType,
    String? callStatus,
    int? callDuration,
    String? audioUrl,
    int? audioDuration,
  });
}

/// @nodoc
class _$MessageModelCopyWithImpl<$Res, $Val extends MessageModel>
    implements $MessageModelCopyWith<$Res> {
  _$MessageModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MessageModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? messageId = null,
    Object? senderId = null,
    Object? senderName = null,
    Object? message = null,
    Object? timestamp = freezed,
    Object? type = null,
    Object? readBy = freezed,
    Object? imageUrl = freezed,
    Object? imageUrls = freezed,
    Object? callType = freezed,
    Object? callStatus = freezed,
    Object? callDuration = freezed,
    Object? audioUrl = freezed,
    Object? audioDuration = freezed,
  }) {
    return _then(
      _value.copyWith(
            messageId: null == messageId
                ? _value.messageId
                : messageId // ignore: cast_nullable_to_non_nullable
                      as String,
            senderId: null == senderId
                ? _value.senderId
                : senderId // ignore: cast_nullable_to_non_nullable
                      as String,
            senderName: null == senderName
                ? _value.senderName
                : senderName // ignore: cast_nullable_to_non_nullable
                      as String,
            message: null == message
                ? _value.message
                : message // ignore: cast_nullable_to_non_nullable
                      as String,
            timestamp: freezed == timestamp
                ? _value.timestamp
                : timestamp // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            readBy: freezed == readBy
                ? _value.readBy
                : readBy // ignore: cast_nullable_to_non_nullable
                      as Map<String, DateTime>?,
            imageUrl: freezed == imageUrl
                ? _value.imageUrl
                : imageUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
            imageUrls: freezed == imageUrls
                ? _value.imageUrls
                : imageUrls // ignore: cast_nullable_to_non_nullable
                      as List<String>?,
            callType: freezed == callType
                ? _value.callType
                : callType // ignore: cast_nullable_to_non_nullable
                      as String?,
            callStatus: freezed == callStatus
                ? _value.callStatus
                : callStatus // ignore: cast_nullable_to_non_nullable
                      as String?,
            callDuration: freezed == callDuration
                ? _value.callDuration
                : callDuration // ignore: cast_nullable_to_non_nullable
                      as int?,
            audioUrl: freezed == audioUrl
                ? _value.audioUrl
                : audioUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
            audioDuration: freezed == audioDuration
                ? _value.audioDuration
                : audioDuration // ignore: cast_nullable_to_non_nullable
                      as int?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$MessageModelImplCopyWith<$Res>
    implements $MessageModelCopyWith<$Res> {
  factory _$$MessageModelImplCopyWith(
    _$MessageModelImpl value,
    $Res Function(_$MessageModelImpl) then,
  ) = __$$MessageModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String messageId,
    String senderId,
    String senderName,
    String message,
    @NullableTimestampConverter() DateTime? timestamp,
    String type,
    @ReadByConverter() Map<String, DateTime>? readBy,
    String? imageUrl,
    List<String>? imageUrls,
    String? callType,
    String? callStatus,
    int? callDuration,
    String? audioUrl,
    int? audioDuration,
  });
}

/// @nodoc
class __$$MessageModelImplCopyWithImpl<$Res>
    extends _$MessageModelCopyWithImpl<$Res, _$MessageModelImpl>
    implements _$$MessageModelImplCopyWith<$Res> {
  __$$MessageModelImplCopyWithImpl(
    _$MessageModelImpl _value,
    $Res Function(_$MessageModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of MessageModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? messageId = null,
    Object? senderId = null,
    Object? senderName = null,
    Object? message = null,
    Object? timestamp = freezed,
    Object? type = null,
    Object? readBy = freezed,
    Object? imageUrl = freezed,
    Object? imageUrls = freezed,
    Object? callType = freezed,
    Object? callStatus = freezed,
    Object? callDuration = freezed,
    Object? audioUrl = freezed,
    Object? audioDuration = freezed,
  }) {
    return _then(
      _$MessageModelImpl(
        messageId: null == messageId
            ? _value.messageId
            : messageId // ignore: cast_nullable_to_non_nullable
                  as String,
        senderId: null == senderId
            ? _value.senderId
            : senderId // ignore: cast_nullable_to_non_nullable
                  as String,
        senderName: null == senderName
            ? _value.senderName
            : senderName // ignore: cast_nullable_to_non_nullable
                  as String,
        message: null == message
            ? _value.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String,
        timestamp: freezed == timestamp
            ? _value.timestamp
            : timestamp // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        readBy: freezed == readBy
            ? _value._readBy
            : readBy // ignore: cast_nullable_to_non_nullable
                  as Map<String, DateTime>?,
        imageUrl: freezed == imageUrl
            ? _value.imageUrl
            : imageUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        imageUrls: freezed == imageUrls
            ? _value._imageUrls
            : imageUrls // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        callType: freezed == callType
            ? _value.callType
            : callType // ignore: cast_nullable_to_non_nullable
                  as String?,
        callStatus: freezed == callStatus
            ? _value.callStatus
            : callStatus // ignore: cast_nullable_to_non_nullable
                  as String?,
        callDuration: freezed == callDuration
            ? _value.callDuration
            : callDuration // ignore: cast_nullable_to_non_nullable
                  as int?,
        audioUrl: freezed == audioUrl
            ? _value.audioUrl
            : audioUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        audioDuration: freezed == audioDuration
            ? _value.audioDuration
            : audioDuration // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$MessageModelImpl extends _MessageModel {
  const _$MessageModelImpl({
    required this.messageId,
    required this.senderId,
    required this.senderName,
    required this.message,
    @NullableTimestampConverter() this.timestamp,
    required this.type,
    @ReadByConverter() final Map<String, DateTime>? readBy,
    this.imageUrl,
    final List<String>? imageUrls,
    this.callType,
    this.callStatus,
    this.callDuration,
    this.audioUrl,
    this.audioDuration,
  }) : _readBy = readBy,
       _imageUrls = imageUrls,
       super._();

  factory _$MessageModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$MessageModelImplFromJson(json);

  @override
  final String messageId;
  @override
  final String senderId;
  @override
  final String senderName;
  @override
  final String message;
  @override
  @NullableTimestampConverter()
  final DateTime? timestamp;
  @override
  final String type;
  final Map<String, DateTime>? _readBy;
  @override
  @ReadByConverter()
  Map<String, DateTime>? get readBy {
    final value = _readBy;
    if (value == null) return null;
    if (_readBy is EqualUnmodifiableMapView) return _readBy;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  final String? imageUrl;
  final List<String>? _imageUrls;
  @override
  List<String>? get imageUrls {
    final value = _imageUrls;
    if (value == null) return null;
    if (_imageUrls is EqualUnmodifiableListView) return _imageUrls;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  // multiple images
  @override
  final String? callType;
  @override
  final String? callStatus;
  @override
  final int? callDuration;
  @override
  final String? audioUrl;
  @override
  final int? audioDuration;

  @override
  String toString() {
    return 'MessageModel(messageId: $messageId, senderId: $senderId, senderName: $senderName, message: $message, timestamp: $timestamp, type: $type, readBy: $readBy, imageUrl: $imageUrl, imageUrls: $imageUrls, callType: $callType, callStatus: $callStatus, callDuration: $callDuration, audioUrl: $audioUrl, audioDuration: $audioDuration)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MessageModelImpl &&
            (identical(other.messageId, messageId) ||
                other.messageId == messageId) &&
            (identical(other.senderId, senderId) ||
                other.senderId == senderId) &&
            (identical(other.senderName, senderName) ||
                other.senderName == senderName) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.type, type) || other.type == type) &&
            const DeepCollectionEquality().equals(other._readBy, _readBy) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            const DeepCollectionEquality().equals(
              other._imageUrls,
              _imageUrls,
            ) &&
            (identical(other.callType, callType) ||
                other.callType == callType) &&
            (identical(other.callStatus, callStatus) ||
                other.callStatus == callStatus) &&
            (identical(other.callDuration, callDuration) ||
                other.callDuration == callDuration) &&
            (identical(other.audioUrl, audioUrl) ||
                other.audioUrl == audioUrl) &&
            (identical(other.audioDuration, audioDuration) ||
                other.audioDuration == audioDuration));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    messageId,
    senderId,
    senderName,
    message,
    timestamp,
    type,
    const DeepCollectionEquality().hash(_readBy),
    imageUrl,
    const DeepCollectionEquality().hash(_imageUrls),
    callType,
    callStatus,
    callDuration,
    audioUrl,
    audioDuration,
  );

  /// Create a copy of MessageModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MessageModelImplCopyWith<_$MessageModelImpl> get copyWith =>
      __$$MessageModelImplCopyWithImpl<_$MessageModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MessageModelImplToJson(this);
  }
}

abstract class _MessageModel extends MessageModel {
  const factory _MessageModel({
    required final String messageId,
    required final String senderId,
    required final String senderName,
    required final String message,
    @NullableTimestampConverter() final DateTime? timestamp,
    required final String type,
    @ReadByConverter() final Map<String, DateTime>? readBy,
    final String? imageUrl,
    final List<String>? imageUrls,
    final String? callType,
    final String? callStatus,
    final int? callDuration,
    final String? audioUrl,
    final int? audioDuration,
  }) = _$MessageModelImpl;
  const _MessageModel._() : super._();

  factory _MessageModel.fromJson(Map<String, dynamic> json) =
      _$MessageModelImpl.fromJson;

  @override
  String get messageId;
  @override
  String get senderId;
  @override
  String get senderName;
  @override
  String get message;
  @override
  @NullableTimestampConverter()
  DateTime? get timestamp;
  @override
  String get type;
  @override
  @ReadByConverter()
  Map<String, DateTime>? get readBy;
  @override
  String? get imageUrl;
  @override
  List<String>? get imageUrls; // multiple images
  @override
  String? get callType;
  @override
  String? get callStatus;
  @override
  int? get callDuration;
  @override
  String? get audioUrl;
  @override
  int? get audioDuration;

  /// Create a copy of MessageModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MessageModelImplCopyWith<_$MessageModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
