// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ChatModel _$ChatModelFromJson(Map<String, dynamic> json) {
  return _ChatModel.fromJson(json);
}

/// @nodoc
mixin _$ChatModel {
  String get chatId => throw _privateConstructorUsedError;
  List<String> get participants => throw _privateConstructorUsedError;
  String get lastMessage => throw _privateConstructorUsedError;
  String get lastSenderId => throw _privateConstructorUsedError;
  @TimestampConverter()
  DateTime get lastMessageTime => throw _privateConstructorUsedError;
  Map<String, int> get unreadCount => throw _privateConstructorUsedError;
  List<String> get deletedBy => throw _privateConstructorUsedError;
  Map<String, dynamic> get deletedAt => throw _privateConstructorUsedError;
  bool get isGroup => throw _privateConstructorUsedError;
  String? get groupName => throw _privateConstructorUsedError;
  String? get groupPhoto => throw _privateConstructorUsedError;
  List<String> get admins => throw _privateConstructorUsedError;

  /// Serializes this ChatModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ChatModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChatModelCopyWith<ChatModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChatModelCopyWith<$Res> {
  factory $ChatModelCopyWith(ChatModel value, $Res Function(ChatModel) then) =
      _$ChatModelCopyWithImpl<$Res, ChatModel>;
  @useResult
  $Res call({
    String chatId,
    List<String> participants,
    String lastMessage,
    String lastSenderId,
    @TimestampConverter() DateTime lastMessageTime,
    Map<String, int> unreadCount,
    List<String> deletedBy,
    Map<String, dynamic> deletedAt,
    bool isGroup,
    String? groupName,
    String? groupPhoto,
    List<String> admins,
  });
}

/// @nodoc
class _$ChatModelCopyWithImpl<$Res, $Val extends ChatModel>
    implements $ChatModelCopyWith<$Res> {
  _$ChatModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChatModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? chatId = null,
    Object? participants = null,
    Object? lastMessage = null,
    Object? lastSenderId = null,
    Object? lastMessageTime = null,
    Object? unreadCount = null,
    Object? deletedBy = null,
    Object? deletedAt = null,
    Object? isGroup = null,
    Object? groupName = freezed,
    Object? groupPhoto = freezed,
    Object? admins = null,
  }) {
    return _then(
      _value.copyWith(
            chatId: null == chatId
                ? _value.chatId
                : chatId // ignore: cast_nullable_to_non_nullable
                      as String,
            participants: null == participants
                ? _value.participants
                : participants // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            lastMessage: null == lastMessage
                ? _value.lastMessage
                : lastMessage // ignore: cast_nullable_to_non_nullable
                      as String,
            lastSenderId: null == lastSenderId
                ? _value.lastSenderId
                : lastSenderId // ignore: cast_nullable_to_non_nullable
                      as String,
            lastMessageTime: null == lastMessageTime
                ? _value.lastMessageTime
                : lastMessageTime // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            unreadCount: null == unreadCount
                ? _value.unreadCount
                : unreadCount // ignore: cast_nullable_to_non_nullable
                      as Map<String, int>,
            deletedBy: null == deletedBy
                ? _value.deletedBy
                : deletedBy // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            deletedAt: null == deletedAt
                ? _value.deletedAt
                : deletedAt // ignore: cast_nullable_to_non_nullable
                      as Map<String, dynamic>,
            isGroup: null == isGroup
                ? _value.isGroup
                : isGroup // ignore: cast_nullable_to_non_nullable
                      as bool,
            groupName: freezed == groupName
                ? _value.groupName
                : groupName // ignore: cast_nullable_to_non_nullable
                      as String?,
            groupPhoto: freezed == groupPhoto
                ? _value.groupPhoto
                : groupPhoto // ignore: cast_nullable_to_non_nullable
                      as String?,
            admins: null == admins
                ? _value.admins
                : admins // ignore: cast_nullable_to_non_nullable
                      as List<String>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ChatModelImplCopyWith<$Res>
    implements $ChatModelCopyWith<$Res> {
  factory _$$ChatModelImplCopyWith(
    _$ChatModelImpl value,
    $Res Function(_$ChatModelImpl) then,
  ) = __$$ChatModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String chatId,
    List<String> participants,
    String lastMessage,
    String lastSenderId,
    @TimestampConverter() DateTime lastMessageTime,
    Map<String, int> unreadCount,
    List<String> deletedBy,
    Map<String, dynamic> deletedAt,
    bool isGroup,
    String? groupName,
    String? groupPhoto,
    List<String> admins,
  });
}

/// @nodoc
class __$$ChatModelImplCopyWithImpl<$Res>
    extends _$ChatModelCopyWithImpl<$Res, _$ChatModelImpl>
    implements _$$ChatModelImplCopyWith<$Res> {
  __$$ChatModelImplCopyWithImpl(
    _$ChatModelImpl _value,
    $Res Function(_$ChatModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ChatModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? chatId = null,
    Object? participants = null,
    Object? lastMessage = null,
    Object? lastSenderId = null,
    Object? lastMessageTime = null,
    Object? unreadCount = null,
    Object? deletedBy = null,
    Object? deletedAt = null,
    Object? isGroup = null,
    Object? groupName = freezed,
    Object? groupPhoto = freezed,
    Object? admins = null,
  }) {
    return _then(
      _$ChatModelImpl(
        chatId: null == chatId
            ? _value.chatId
            : chatId // ignore: cast_nullable_to_non_nullable
                  as String,
        participants: null == participants
            ? _value._participants
            : participants // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        lastMessage: null == lastMessage
            ? _value.lastMessage
            : lastMessage // ignore: cast_nullable_to_non_nullable
                  as String,
        lastSenderId: null == lastSenderId
            ? _value.lastSenderId
            : lastSenderId // ignore: cast_nullable_to_non_nullable
                  as String,
        lastMessageTime: null == lastMessageTime
            ? _value.lastMessageTime
            : lastMessageTime // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        unreadCount: null == unreadCount
            ? _value._unreadCount
            : unreadCount // ignore: cast_nullable_to_non_nullable
                  as Map<String, int>,
        deletedBy: null == deletedBy
            ? _value._deletedBy
            : deletedBy // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        deletedAt: null == deletedAt
            ? _value._deletedAt
            : deletedAt // ignore: cast_nullable_to_non_nullable
                  as Map<String, dynamic>,
        isGroup: null == isGroup
            ? _value.isGroup
            : isGroup // ignore: cast_nullable_to_non_nullable
                  as bool,
        groupName: freezed == groupName
            ? _value.groupName
            : groupName // ignore: cast_nullable_to_non_nullable
                  as String?,
        groupPhoto: freezed == groupPhoto
            ? _value.groupPhoto
            : groupPhoto // ignore: cast_nullable_to_non_nullable
                  as String?,
        admins: null == admins
            ? _value._admins
            : admins // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ChatModelImpl extends _ChatModel {
  const _$ChatModelImpl({
    required this.chatId,
    final List<String> participants = const [],
    required this.lastMessage,
    required this.lastSenderId,
    @TimestampConverter() required this.lastMessageTime,
    final Map<String, int> unreadCount = const {},
    final List<String> deletedBy = const [],
    final Map<String, dynamic> deletedAt = const {},
    this.isGroup = false,
    this.groupName,
    this.groupPhoto,
    final List<String> admins = const [],
  }) : _participants = participants,
       _unreadCount = unreadCount,
       _deletedBy = deletedBy,
       _deletedAt = deletedAt,
       _admins = admins,
       super._();

  factory _$ChatModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChatModelImplFromJson(json);

  @override
  final String chatId;
  final List<String> _participants;
  @override
  @JsonKey()
  List<String> get participants {
    if (_participants is EqualUnmodifiableListView) return _participants;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_participants);
  }

  @override
  final String lastMessage;
  @override
  final String lastSenderId;
  @override
  @TimestampConverter()
  final DateTime lastMessageTime;
  final Map<String, int> _unreadCount;
  @override
  @JsonKey()
  Map<String, int> get unreadCount {
    if (_unreadCount is EqualUnmodifiableMapView) return _unreadCount;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_unreadCount);
  }

  final List<String> _deletedBy;
  @override
  @JsonKey()
  List<String> get deletedBy {
    if (_deletedBy is EqualUnmodifiableListView) return _deletedBy;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_deletedBy);
  }

  final Map<String, dynamic> _deletedAt;
  @override
  @JsonKey()
  Map<String, dynamic> get deletedAt {
    if (_deletedAt is EqualUnmodifiableMapView) return _deletedAt;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_deletedAt);
  }

  @override
  @JsonKey()
  final bool isGroup;
  @override
  final String? groupName;
  @override
  final String? groupPhoto;
  final List<String> _admins;
  @override
  @JsonKey()
  List<String> get admins {
    if (_admins is EqualUnmodifiableListView) return _admins;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_admins);
  }

  @override
  String toString() {
    return 'ChatModel(chatId: $chatId, participants: $participants, lastMessage: $lastMessage, lastSenderId: $lastSenderId, lastMessageTime: $lastMessageTime, unreadCount: $unreadCount, deletedBy: $deletedBy, deletedAt: $deletedAt, isGroup: $isGroup, groupName: $groupName, groupPhoto: $groupPhoto, admins: $admins)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChatModelImpl &&
            (identical(other.chatId, chatId) || other.chatId == chatId) &&
            const DeepCollectionEquality().equals(
              other._participants,
              _participants,
            ) &&
            (identical(other.lastMessage, lastMessage) ||
                other.lastMessage == lastMessage) &&
            (identical(other.lastSenderId, lastSenderId) ||
                other.lastSenderId == lastSenderId) &&
            (identical(other.lastMessageTime, lastMessageTime) ||
                other.lastMessageTime == lastMessageTime) &&
            const DeepCollectionEquality().equals(
              other._unreadCount,
              _unreadCount,
            ) &&
            const DeepCollectionEquality().equals(
              other._deletedBy,
              _deletedBy,
            ) &&
            const DeepCollectionEquality().equals(
              other._deletedAt,
              _deletedAt,
            ) &&
            (identical(other.isGroup, isGroup) || other.isGroup == isGroup) &&
            (identical(other.groupName, groupName) ||
                other.groupName == groupName) &&
            (identical(other.groupPhoto, groupPhoto) ||
                other.groupPhoto == groupPhoto) &&
            const DeepCollectionEquality().equals(other._admins, _admins));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    chatId,
    const DeepCollectionEquality().hash(_participants),
    lastMessage,
    lastSenderId,
    lastMessageTime,
    const DeepCollectionEquality().hash(_unreadCount),
    const DeepCollectionEquality().hash(_deletedBy),
    const DeepCollectionEquality().hash(_deletedAt),
    isGroup,
    groupName,
    groupPhoto,
    const DeepCollectionEquality().hash(_admins),
  );

  /// Create a copy of ChatModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChatModelImplCopyWith<_$ChatModelImpl> get copyWith =>
      __$$ChatModelImplCopyWithImpl<_$ChatModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ChatModelImplToJson(this);
  }
}

abstract class _ChatModel extends ChatModel {
  const factory _ChatModel({
    required final String chatId,
    final List<String> participants,
    required final String lastMessage,
    required final String lastSenderId,
    @TimestampConverter() required final DateTime lastMessageTime,
    final Map<String, int> unreadCount,
    final List<String> deletedBy,
    final Map<String, dynamic> deletedAt,
    final bool isGroup,
    final String? groupName,
    final String? groupPhoto,
    final List<String> admins,
  }) = _$ChatModelImpl;
  const _ChatModel._() : super._();

  factory _ChatModel.fromJson(Map<String, dynamic> json) =
      _$ChatModelImpl.fromJson;

  @override
  String get chatId;
  @override
  List<String> get participants;
  @override
  String get lastMessage;
  @override
  String get lastSenderId;
  @override
  @TimestampConverter()
  DateTime get lastMessageTime;
  @override
  Map<String, int> get unreadCount;
  @override
  List<String> get deletedBy;
  @override
  Map<String, dynamic> get deletedAt;
  @override
  bool get isGroup;
  @override
  String? get groupName;
  @override
  String? get groupPhoto;
  @override
  List<String> get admins;

  /// Create a copy of ChatModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChatModelImplCopyWith<_$ChatModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
