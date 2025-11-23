// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'story_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

StoryModel _$StoryModelFromJson(Map<String, dynamic> json) {
  return _StoryModel.fromJson(json);
}

/// @nodoc
mixin _$StoryModel {
  String get storyId => throw _privateConstructorUsedError;
  String get userId => throw _privateConstructorUsedError;
  String get userName => throw _privateConstructorUsedError;
  String? get userPhotoUrl => throw _privateConstructorUsedError;
  String get mediaUrl => throw _privateConstructorUsedError;
  String get mediaType =>
      throw _privateConstructorUsedError; // 'image' or 'video'
  @TimestampConverter()
  DateTime get createdAt => throw _privateConstructorUsedError;
  List<String> get viewedBy => throw _privateConstructorUsedError;

  /// Serializes this StoryModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of StoryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StoryModelCopyWith<StoryModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StoryModelCopyWith<$Res> {
  factory $StoryModelCopyWith(
    StoryModel value,
    $Res Function(StoryModel) then,
  ) = _$StoryModelCopyWithImpl<$Res, StoryModel>;
  @useResult
  $Res call({
    String storyId,
    String userId,
    String userName,
    String? userPhotoUrl,
    String mediaUrl,
    String mediaType,
    @TimestampConverter() DateTime createdAt,
    List<String> viewedBy,
  });
}

/// @nodoc
class _$StoryModelCopyWithImpl<$Res, $Val extends StoryModel>
    implements $StoryModelCopyWith<$Res> {
  _$StoryModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StoryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? storyId = null,
    Object? userId = null,
    Object? userName = null,
    Object? userPhotoUrl = freezed,
    Object? mediaUrl = null,
    Object? mediaType = null,
    Object? createdAt = null,
    Object? viewedBy = null,
  }) {
    return _then(
      _value.copyWith(
            storyId: null == storyId
                ? _value.storyId
                : storyId // ignore: cast_nullable_to_non_nullable
                      as String,
            userId: null == userId
                ? _value.userId
                : userId // ignore: cast_nullable_to_non_nullable
                      as String,
            userName: null == userName
                ? _value.userName
                : userName // ignore: cast_nullable_to_non_nullable
                      as String,
            userPhotoUrl: freezed == userPhotoUrl
                ? _value.userPhotoUrl
                : userPhotoUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
            mediaUrl: null == mediaUrl
                ? _value.mediaUrl
                : mediaUrl // ignore: cast_nullable_to_non_nullable
                      as String,
            mediaType: null == mediaType
                ? _value.mediaType
                : mediaType // ignore: cast_nullable_to_non_nullable
                      as String,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            viewedBy: null == viewedBy
                ? _value.viewedBy
                : viewedBy // ignore: cast_nullable_to_non_nullable
                      as List<String>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$StoryModelImplCopyWith<$Res>
    implements $StoryModelCopyWith<$Res> {
  factory _$$StoryModelImplCopyWith(
    _$StoryModelImpl value,
    $Res Function(_$StoryModelImpl) then,
  ) = __$$StoryModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String storyId,
    String userId,
    String userName,
    String? userPhotoUrl,
    String mediaUrl,
    String mediaType,
    @TimestampConverter() DateTime createdAt,
    List<String> viewedBy,
  });
}

/// @nodoc
class __$$StoryModelImplCopyWithImpl<$Res>
    extends _$StoryModelCopyWithImpl<$Res, _$StoryModelImpl>
    implements _$$StoryModelImplCopyWith<$Res> {
  __$$StoryModelImplCopyWithImpl(
    _$StoryModelImpl _value,
    $Res Function(_$StoryModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of StoryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? storyId = null,
    Object? userId = null,
    Object? userName = null,
    Object? userPhotoUrl = freezed,
    Object? mediaUrl = null,
    Object? mediaType = null,
    Object? createdAt = null,
    Object? viewedBy = null,
  }) {
    return _then(
      _$StoryModelImpl(
        storyId: null == storyId
            ? _value.storyId
            : storyId // ignore: cast_nullable_to_non_nullable
                  as String,
        userId: null == userId
            ? _value.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
        userName: null == userName
            ? _value.userName
            : userName // ignore: cast_nullable_to_non_nullable
                  as String,
        userPhotoUrl: freezed == userPhotoUrl
            ? _value.userPhotoUrl
            : userPhotoUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        mediaUrl: null == mediaUrl
            ? _value.mediaUrl
            : mediaUrl // ignore: cast_nullable_to_non_nullable
                  as String,
        mediaType: null == mediaType
            ? _value.mediaType
            : mediaType // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        viewedBy: null == viewedBy
            ? _value._viewedBy
            : viewedBy // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$StoryModelImpl extends _StoryModel {
  const _$StoryModelImpl({
    required this.storyId,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.mediaUrl,
    required this.mediaType,
    @TimestampConverter() required this.createdAt,
    required final List<String> viewedBy,
  }) : _viewedBy = viewedBy,
       super._();

  factory _$StoryModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$StoryModelImplFromJson(json);

  @override
  final String storyId;
  @override
  final String userId;
  @override
  final String userName;
  @override
  final String? userPhotoUrl;
  @override
  final String mediaUrl;
  @override
  final String mediaType;
  // 'image' or 'video'
  @override
  @TimestampConverter()
  final DateTime createdAt;
  final List<String> _viewedBy;
  @override
  List<String> get viewedBy {
    if (_viewedBy is EqualUnmodifiableListView) return _viewedBy;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_viewedBy);
  }

  @override
  String toString() {
    return 'StoryModel(storyId: $storyId, userId: $userId, userName: $userName, userPhotoUrl: $userPhotoUrl, mediaUrl: $mediaUrl, mediaType: $mediaType, createdAt: $createdAt, viewedBy: $viewedBy)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StoryModelImpl &&
            (identical(other.storyId, storyId) || other.storyId == storyId) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.userName, userName) ||
                other.userName == userName) &&
            (identical(other.userPhotoUrl, userPhotoUrl) ||
                other.userPhotoUrl == userPhotoUrl) &&
            (identical(other.mediaUrl, mediaUrl) ||
                other.mediaUrl == mediaUrl) &&
            (identical(other.mediaType, mediaType) ||
                other.mediaType == mediaType) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            const DeepCollectionEquality().equals(other._viewedBy, _viewedBy));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    storyId,
    userId,
    userName,
    userPhotoUrl,
    mediaUrl,
    mediaType,
    createdAt,
    const DeepCollectionEquality().hash(_viewedBy),
  );

  /// Create a copy of StoryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StoryModelImplCopyWith<_$StoryModelImpl> get copyWith =>
      __$$StoryModelImplCopyWithImpl<_$StoryModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$StoryModelImplToJson(this);
  }
}

abstract class _StoryModel extends StoryModel {
  const factory _StoryModel({
    required final String storyId,
    required final String userId,
    required final String userName,
    final String? userPhotoUrl,
    required final String mediaUrl,
    required final String mediaType,
    @TimestampConverter() required final DateTime createdAt,
    required final List<String> viewedBy,
  }) = _$StoryModelImpl;
  const _StoryModel._() : super._();

  factory _StoryModel.fromJson(Map<String, dynamic> json) =
      _$StoryModelImpl.fromJson;

  @override
  String get storyId;
  @override
  String get userId;
  @override
  String get userName;
  @override
  String? get userPhotoUrl;
  @override
  String get mediaUrl;
  @override
  String get mediaType; // 'image' or 'video'
  @override
  @TimestampConverter()
  DateTime get createdAt;
  @override
  List<String> get viewedBy;

  /// Create a copy of StoryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StoryModelImplCopyWith<_$StoryModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$UserStories {
  String get userId => throw _privateConstructorUsedError;
  String get userName => throw _privateConstructorUsedError;
  String? get userPhotoUrl => throw _privateConstructorUsedError;
  List<StoryModel> get stories => throw _privateConstructorUsedError;

  /// Create a copy of UserStories
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserStoriesCopyWith<UserStories> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserStoriesCopyWith<$Res> {
  factory $UserStoriesCopyWith(
    UserStories value,
    $Res Function(UserStories) then,
  ) = _$UserStoriesCopyWithImpl<$Res, UserStories>;
  @useResult
  $Res call({
    String userId,
    String userName,
    String? userPhotoUrl,
    List<StoryModel> stories,
  });
}

/// @nodoc
class _$UserStoriesCopyWithImpl<$Res, $Val extends UserStories>
    implements $UserStoriesCopyWith<$Res> {
  _$UserStoriesCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserStories
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? userId = null,
    Object? userName = null,
    Object? userPhotoUrl = freezed,
    Object? stories = null,
  }) {
    return _then(
      _value.copyWith(
            userId: null == userId
                ? _value.userId
                : userId // ignore: cast_nullable_to_non_nullable
                      as String,
            userName: null == userName
                ? _value.userName
                : userName // ignore: cast_nullable_to_non_nullable
                      as String,
            userPhotoUrl: freezed == userPhotoUrl
                ? _value.userPhotoUrl
                : userPhotoUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
            stories: null == stories
                ? _value.stories
                : stories // ignore: cast_nullable_to_non_nullable
                      as List<StoryModel>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$UserStoriesImplCopyWith<$Res>
    implements $UserStoriesCopyWith<$Res> {
  factory _$$UserStoriesImplCopyWith(
    _$UserStoriesImpl value,
    $Res Function(_$UserStoriesImpl) then,
  ) = __$$UserStoriesImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String userId,
    String userName,
    String? userPhotoUrl,
    List<StoryModel> stories,
  });
}

/// @nodoc
class __$$UserStoriesImplCopyWithImpl<$Res>
    extends _$UserStoriesCopyWithImpl<$Res, _$UserStoriesImpl>
    implements _$$UserStoriesImplCopyWith<$Res> {
  __$$UserStoriesImplCopyWithImpl(
    _$UserStoriesImpl _value,
    $Res Function(_$UserStoriesImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of UserStories
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? userId = null,
    Object? userName = null,
    Object? userPhotoUrl = freezed,
    Object? stories = null,
  }) {
    return _then(
      _$UserStoriesImpl(
        userId: null == userId
            ? _value.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
        userName: null == userName
            ? _value.userName
            : userName // ignore: cast_nullable_to_non_nullable
                  as String,
        userPhotoUrl: freezed == userPhotoUrl
            ? _value.userPhotoUrl
            : userPhotoUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        stories: null == stories
            ? _value._stories
            : stories // ignore: cast_nullable_to_non_nullable
                  as List<StoryModel>,
      ),
    );
  }
}

/// @nodoc

class _$UserStoriesImpl extends _UserStories {
  const _$UserStoriesImpl({
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required final List<StoryModel> stories,
  }) : _stories = stories,
       super._();

  @override
  final String userId;
  @override
  final String userName;
  @override
  final String? userPhotoUrl;
  final List<StoryModel> _stories;
  @override
  List<StoryModel> get stories {
    if (_stories is EqualUnmodifiableListView) return _stories;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_stories);
  }

  @override
  String toString() {
    return 'UserStories(userId: $userId, userName: $userName, userPhotoUrl: $userPhotoUrl, stories: $stories)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserStoriesImpl &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.userName, userName) ||
                other.userName == userName) &&
            (identical(other.userPhotoUrl, userPhotoUrl) ||
                other.userPhotoUrl == userPhotoUrl) &&
            const DeepCollectionEquality().equals(other._stories, _stories));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    userId,
    userName,
    userPhotoUrl,
    const DeepCollectionEquality().hash(_stories),
  );

  /// Create a copy of UserStories
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserStoriesImplCopyWith<_$UserStoriesImpl> get copyWith =>
      __$$UserStoriesImplCopyWithImpl<_$UserStoriesImpl>(this, _$identity);
}

abstract class _UserStories extends UserStories {
  const factory _UserStories({
    required final String userId,
    required final String userName,
    final String? userPhotoUrl,
    required final List<StoryModel> stories,
  }) = _$UserStoriesImpl;
  const _UserStories._() : super._();

  @override
  String get userId;
  @override
  String get userName;
  @override
  String? get userPhotoUrl;
  @override
  List<StoryModel> get stories;

  /// Create a copy of UserStories
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserStoriesImplCopyWith<_$UserStoriesImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
