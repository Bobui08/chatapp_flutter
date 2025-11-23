// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'qr_data_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

QRDataModel _$QRDataModelFromJson(Map<String, dynamic> json) {
  return _QRDataModel.fromJson(json);
}

/// @nodoc
mixin _$QRDataModel {
  String get userId => throw _privateConstructorUsedError;
  String get userName => throw _privateConstructorUsedError;
  String? get photoURL => throw _privateConstructorUsedError;
  int get timestamp => throw _privateConstructorUsedError;

  /// Serializes this QRDataModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of QRDataModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $QRDataModelCopyWith<QRDataModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $QRDataModelCopyWith<$Res> {
  factory $QRDataModelCopyWith(
    QRDataModel value,
    $Res Function(QRDataModel) then,
  ) = _$QRDataModelCopyWithImpl<$Res, QRDataModel>;
  @useResult
  $Res call({String userId, String userName, String? photoURL, int timestamp});
}

/// @nodoc
class _$QRDataModelCopyWithImpl<$Res, $Val extends QRDataModel>
    implements $QRDataModelCopyWith<$Res> {
  _$QRDataModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of QRDataModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? userId = null,
    Object? userName = null,
    Object? photoURL = freezed,
    Object? timestamp = null,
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
            photoURL: freezed == photoURL
                ? _value.photoURL
                : photoURL // ignore: cast_nullable_to_non_nullable
                      as String?,
            timestamp: null == timestamp
                ? _value.timestamp
                : timestamp // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$QRDataModelImplCopyWith<$Res>
    implements $QRDataModelCopyWith<$Res> {
  factory _$$QRDataModelImplCopyWith(
    _$QRDataModelImpl value,
    $Res Function(_$QRDataModelImpl) then,
  ) = __$$QRDataModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String userId, String userName, String? photoURL, int timestamp});
}

/// @nodoc
class __$$QRDataModelImplCopyWithImpl<$Res>
    extends _$QRDataModelCopyWithImpl<$Res, _$QRDataModelImpl>
    implements _$$QRDataModelImplCopyWith<$Res> {
  __$$QRDataModelImplCopyWithImpl(
    _$QRDataModelImpl _value,
    $Res Function(_$QRDataModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of QRDataModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? userId = null,
    Object? userName = null,
    Object? photoURL = freezed,
    Object? timestamp = null,
  }) {
    return _then(
      _$QRDataModelImpl(
        userId: null == userId
            ? _value.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
        userName: null == userName
            ? _value.userName
            : userName // ignore: cast_nullable_to_non_nullable
                  as String,
        photoURL: freezed == photoURL
            ? _value.photoURL
            : photoURL // ignore: cast_nullable_to_non_nullable
                  as String?,
        timestamp: null == timestamp
            ? _value.timestamp
            : timestamp // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$QRDataModelImpl extends _QRDataModel {
  const _$QRDataModelImpl({
    required this.userId,
    required this.userName,
    this.photoURL,
    required this.timestamp,
  }) : super._();

  factory _$QRDataModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$QRDataModelImplFromJson(json);

  @override
  final String userId;
  @override
  final String userName;
  @override
  final String? photoURL;
  @override
  final int timestamp;

  @override
  String toString() {
    return 'QRDataModel(userId: $userId, userName: $userName, photoURL: $photoURL, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$QRDataModelImpl &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.userName, userName) ||
                other.userName == userName) &&
            (identical(other.photoURL, photoURL) ||
                other.photoURL == photoURL) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, userId, userName, photoURL, timestamp);

  /// Create a copy of QRDataModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$QRDataModelImplCopyWith<_$QRDataModelImpl> get copyWith =>
      __$$QRDataModelImplCopyWithImpl<_$QRDataModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$QRDataModelImplToJson(this);
  }
}

abstract class _QRDataModel extends QRDataModel {
  const factory _QRDataModel({
    required final String userId,
    required final String userName,
    final String? photoURL,
    required final int timestamp,
  }) = _$QRDataModelImpl;
  const _QRDataModel._() : super._();

  factory _QRDataModel.fromJson(Map<String, dynamic> json) =
      _$QRDataModelImpl.fromJson;

  @override
  String get userId;
  @override
  String get userName;
  @override
  String? get photoURL;
  @override
  int get timestamp;

  /// Create a copy of QRDataModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$QRDataModelImplCopyWith<_$QRDataModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
