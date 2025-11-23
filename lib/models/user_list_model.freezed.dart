// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_list_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

UserListTileState _$UserListTileStateFromJson(Map<String, dynamic> json) {
  return _UserListTileState.fromJson(json);
}

/// @nodoc
mixin _$UserListTileState {
  bool get isLoading => throw _privateConstructorUsedError;
  String? get requestStatus => throw _privateConstructorUsedError;
  bool get areFriends => throw _privateConstructorUsedError;
  bool get isRequestSender => throw _privateConstructorUsedError;
  String? get pendingRequestId => throw _privateConstructorUsedError;

  /// Serializes this UserListTileState to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserListTileState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserListTileStateCopyWith<UserListTileState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserListTileStateCopyWith<$Res> {
  factory $UserListTileStateCopyWith(
    UserListTileState value,
    $Res Function(UserListTileState) then,
  ) = _$UserListTileStateCopyWithImpl<$Res, UserListTileState>;
  @useResult
  $Res call({
    bool isLoading,
    String? requestStatus,
    bool areFriends,
    bool isRequestSender,
    String? pendingRequestId,
  });
}

/// @nodoc
class _$UserListTileStateCopyWithImpl<$Res, $Val extends UserListTileState>
    implements $UserListTileStateCopyWith<$Res> {
  _$UserListTileStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserListTileState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? requestStatus = freezed,
    Object? areFriends = null,
    Object? isRequestSender = null,
    Object? pendingRequestId = freezed,
  }) {
    return _then(
      _value.copyWith(
            isLoading: null == isLoading
                ? _value.isLoading
                : isLoading // ignore: cast_nullable_to_non_nullable
                      as bool,
            requestStatus: freezed == requestStatus
                ? _value.requestStatus
                : requestStatus // ignore: cast_nullable_to_non_nullable
                      as String?,
            areFriends: null == areFriends
                ? _value.areFriends
                : areFriends // ignore: cast_nullable_to_non_nullable
                      as bool,
            isRequestSender: null == isRequestSender
                ? _value.isRequestSender
                : isRequestSender // ignore: cast_nullable_to_non_nullable
                      as bool,
            pendingRequestId: freezed == pendingRequestId
                ? _value.pendingRequestId
                : pendingRequestId // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$UserListTileStateImplCopyWith<$Res>
    implements $UserListTileStateCopyWith<$Res> {
  factory _$$UserListTileStateImplCopyWith(
    _$UserListTileStateImpl value,
    $Res Function(_$UserListTileStateImpl) then,
  ) = __$$UserListTileStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    bool isLoading,
    String? requestStatus,
    bool areFriends,
    bool isRequestSender,
    String? pendingRequestId,
  });
}

/// @nodoc
class __$$UserListTileStateImplCopyWithImpl<$Res>
    extends _$UserListTileStateCopyWithImpl<$Res, _$UserListTileStateImpl>
    implements _$$UserListTileStateImplCopyWith<$Res> {
  __$$UserListTileStateImplCopyWithImpl(
    _$UserListTileStateImpl _value,
    $Res Function(_$UserListTileStateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of UserListTileState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? requestStatus = freezed,
    Object? areFriends = null,
    Object? isRequestSender = null,
    Object? pendingRequestId = freezed,
  }) {
    return _then(
      _$UserListTileStateImpl(
        isLoading: null == isLoading
            ? _value.isLoading
            : isLoading // ignore: cast_nullable_to_non_nullable
                  as bool,
        requestStatus: freezed == requestStatus
            ? _value.requestStatus
            : requestStatus // ignore: cast_nullable_to_non_nullable
                  as String?,
        areFriends: null == areFriends
            ? _value.areFriends
            : areFriends // ignore: cast_nullable_to_non_nullable
                  as bool,
        isRequestSender: null == isRequestSender
            ? _value.isRequestSender
            : isRequestSender // ignore: cast_nullable_to_non_nullable
                  as bool,
        pendingRequestId: freezed == pendingRequestId
            ? _value.pendingRequestId
            : pendingRequestId // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$UserListTileStateImpl implements _UserListTileState {
  const _$UserListTileStateImpl({
    this.isLoading = false,
    this.requestStatus,
    this.areFriends = false,
    this.isRequestSender = false,
    this.pendingRequestId,
  });

  factory _$UserListTileStateImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserListTileStateImplFromJson(json);

  @override
  @JsonKey()
  final bool isLoading;
  @override
  final String? requestStatus;
  @override
  @JsonKey()
  final bool areFriends;
  @override
  @JsonKey()
  final bool isRequestSender;
  @override
  final String? pendingRequestId;

  @override
  String toString() {
    return 'UserListTileState(isLoading: $isLoading, requestStatus: $requestStatus, areFriends: $areFriends, isRequestSender: $isRequestSender, pendingRequestId: $pendingRequestId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserListTileStateImpl &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.requestStatus, requestStatus) ||
                other.requestStatus == requestStatus) &&
            (identical(other.areFriends, areFriends) ||
                other.areFriends == areFriends) &&
            (identical(other.isRequestSender, isRequestSender) ||
                other.isRequestSender == isRequestSender) &&
            (identical(other.pendingRequestId, pendingRequestId) ||
                other.pendingRequestId == pendingRequestId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    isLoading,
    requestStatus,
    areFriends,
    isRequestSender,
    pendingRequestId,
  );

  /// Create a copy of UserListTileState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserListTileStateImplCopyWith<_$UserListTileStateImpl> get copyWith =>
      __$$UserListTileStateImplCopyWithImpl<_$UserListTileStateImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$UserListTileStateImplToJson(this);
  }
}

abstract class _UserListTileState implements UserListTileState {
  const factory _UserListTileState({
    final bool isLoading,
    final String? requestStatus,
    final bool areFriends,
    final bool isRequestSender,
    final String? pendingRequestId,
  }) = _$UserListTileStateImpl;

  factory _UserListTileState.fromJson(Map<String, dynamic> json) =
      _$UserListTileStateImpl.fromJson;

  @override
  bool get isLoading;
  @override
  String? get requestStatus;
  @override
  bool get areFriends;
  @override
  bool get isRequestSender;
  @override
  String? get pendingRequestId;

  /// Create a copy of UserListTileState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserListTileStateImplCopyWith<_$UserListTileStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
