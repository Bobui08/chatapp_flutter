// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

AuthFormState _$AuthFormStateFromJson(Map<String, dynamic> json) {
  return _AuthFormState.fromJson(json);
}

/// @nodoc
mixin _$AuthFormState {
  String get name => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  String get password => throw _privateConstructorUsedError;
  String? get nameError => throw _privateConstructorUsedError;
  String? get emailError => throw _privateConstructorUsedError;
  String? get passwordError => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isPasswordHidden => throw _privateConstructorUsedError;

  /// Serializes this AuthFormState to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AuthFormState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AuthFormStateCopyWith<AuthFormState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthFormStateCopyWith<$Res> {
  factory $AuthFormStateCopyWith(
    AuthFormState value,
    $Res Function(AuthFormState) then,
  ) = _$AuthFormStateCopyWithImpl<$Res, AuthFormState>;
  @useResult
  $Res call({
    String name,
    String email,
    String password,
    String? nameError,
    String? emailError,
    String? passwordError,
    bool isLoading,
    bool isPasswordHidden,
  });
}

/// @nodoc
class _$AuthFormStateCopyWithImpl<$Res, $Val extends AuthFormState>
    implements $AuthFormStateCopyWith<$Res> {
  _$AuthFormStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AuthFormState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? email = null,
    Object? password = null,
    Object? nameError = freezed,
    Object? emailError = freezed,
    Object? passwordError = freezed,
    Object? isLoading = null,
    Object? isPasswordHidden = null,
  }) {
    return _then(
      _value.copyWith(
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            email: null == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                      as String,
            password: null == password
                ? _value.password
                : password // ignore: cast_nullable_to_non_nullable
                      as String,
            nameError: freezed == nameError
                ? _value.nameError
                : nameError // ignore: cast_nullable_to_non_nullable
                      as String?,
            emailError: freezed == emailError
                ? _value.emailError
                : emailError // ignore: cast_nullable_to_non_nullable
                      as String?,
            passwordError: freezed == passwordError
                ? _value.passwordError
                : passwordError // ignore: cast_nullable_to_non_nullable
                      as String?,
            isLoading: null == isLoading
                ? _value.isLoading
                : isLoading // ignore: cast_nullable_to_non_nullable
                      as bool,
            isPasswordHidden: null == isPasswordHidden
                ? _value.isPasswordHidden
                : isPasswordHidden // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AuthFormStateImplCopyWith<$Res>
    implements $AuthFormStateCopyWith<$Res> {
  factory _$$AuthFormStateImplCopyWith(
    _$AuthFormStateImpl value,
    $Res Function(_$AuthFormStateImpl) then,
  ) = __$$AuthFormStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String name,
    String email,
    String password,
    String? nameError,
    String? emailError,
    String? passwordError,
    bool isLoading,
    bool isPasswordHidden,
  });
}

/// @nodoc
class __$$AuthFormStateImplCopyWithImpl<$Res>
    extends _$AuthFormStateCopyWithImpl<$Res, _$AuthFormStateImpl>
    implements _$$AuthFormStateImplCopyWith<$Res> {
  __$$AuthFormStateImplCopyWithImpl(
    _$AuthFormStateImpl _value,
    $Res Function(_$AuthFormStateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AuthFormState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? email = null,
    Object? password = null,
    Object? nameError = freezed,
    Object? emailError = freezed,
    Object? passwordError = freezed,
    Object? isLoading = null,
    Object? isPasswordHidden = null,
  }) {
    return _then(
      _$AuthFormStateImpl(
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        email: null == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String,
        password: null == password
            ? _value.password
            : password // ignore: cast_nullable_to_non_nullable
                  as String,
        nameError: freezed == nameError
            ? _value.nameError
            : nameError // ignore: cast_nullable_to_non_nullable
                  as String?,
        emailError: freezed == emailError
            ? _value.emailError
            : emailError // ignore: cast_nullable_to_non_nullable
                  as String?,
        passwordError: freezed == passwordError
            ? _value.passwordError
            : passwordError // ignore: cast_nullable_to_non_nullable
                  as String?,
        isLoading: null == isLoading
            ? _value.isLoading
            : isLoading // ignore: cast_nullable_to_non_nullable
                  as bool,
        isPasswordHidden: null == isPasswordHidden
            ? _value.isPasswordHidden
            : isPasswordHidden // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$AuthFormStateImpl extends _AuthFormState {
  const _$AuthFormStateImpl({
    this.name = '',
    this.email = '',
    this.password = '',
    this.nameError,
    this.emailError,
    this.passwordError,
    this.isLoading = false,
    this.isPasswordHidden = true,
  }) : super._();

  factory _$AuthFormStateImpl.fromJson(Map<String, dynamic> json) =>
      _$$AuthFormStateImplFromJson(json);

  @override
  @JsonKey()
  final String name;
  @override
  @JsonKey()
  final String email;
  @override
  @JsonKey()
  final String password;
  @override
  final String? nameError;
  @override
  final String? emailError;
  @override
  final String? passwordError;
  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isPasswordHidden;

  @override
  String toString() {
    return 'AuthFormState(name: $name, email: $email, password: $password, nameError: $nameError, emailError: $emailError, passwordError: $passwordError, isLoading: $isLoading, isPasswordHidden: $isPasswordHidden)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthFormStateImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.password, password) ||
                other.password == password) &&
            (identical(other.nameError, nameError) ||
                other.nameError == nameError) &&
            (identical(other.emailError, emailError) ||
                other.emailError == emailError) &&
            (identical(other.passwordError, passwordError) ||
                other.passwordError == passwordError) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isPasswordHidden, isPasswordHidden) ||
                other.isPasswordHidden == isPasswordHidden));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    name,
    email,
    password,
    nameError,
    emailError,
    passwordError,
    isLoading,
    isPasswordHidden,
  );

  /// Create a copy of AuthFormState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthFormStateImplCopyWith<_$AuthFormStateImpl> get copyWith =>
      __$$AuthFormStateImplCopyWithImpl<_$AuthFormStateImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AuthFormStateImplToJson(this);
  }
}

abstract class _AuthFormState extends AuthFormState {
  const factory _AuthFormState({
    final String name,
    final String email,
    final String password,
    final String? nameError,
    final String? emailError,
    final String? passwordError,
    final bool isLoading,
    final bool isPasswordHidden,
  }) = _$AuthFormStateImpl;
  const _AuthFormState._() : super._();

  factory _AuthFormState.fromJson(Map<String, dynamic> json) =
      _$AuthFormStateImpl.fromJson;

  @override
  String get name;
  @override
  String get email;
  @override
  String get password;
  @override
  String? get nameError;
  @override
  String? get emailError;
  @override
  String? get passwordError;
  @override
  bool get isLoading;
  @override
  bool get isPasswordHidden;

  /// Create a copy of AuthFormState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthFormStateImplCopyWith<_$AuthFormStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
