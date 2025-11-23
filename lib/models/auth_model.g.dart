// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AuthFormStateImpl _$$AuthFormStateImplFromJson(Map<String, dynamic> json) =>
    _$AuthFormStateImpl(
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      password: json['password'] as String? ?? '',
      nameError: json['nameError'] as String?,
      emailError: json['emailError'] as String?,
      passwordError: json['passwordError'] as String?,
      isLoading: json['isLoading'] as bool? ?? false,
      isPasswordHidden: json['isPasswordHidden'] as bool? ?? true,
    );

Map<String, dynamic> _$$AuthFormStateImplToJson(_$AuthFormStateImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'email': instance.email,
      'password': instance.password,
      'nameError': instance.nameError,
      'emailError': instance.emailError,
      'passwordError': instance.passwordError,
      'isLoading': instance.isLoading,
      'isPasswordHidden': instance.isPasswordHidden,
    };
