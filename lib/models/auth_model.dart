import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_model.freezed.dart';
part 'auth_model.g.dart';

@freezed
sealed class AuthFormState with _$AuthFormState {
  const AuthFormState._();

  const factory AuthFormState({
    @Default('') String name,
    @Default('') String email,
    @Default('') String password,
    String? nameError,
    String? emailError,
    String? passwordError,
    @Default(false) bool isLoading,
    @Default(true) bool isPasswordHidden,
  }) = _AuthFormState;

  factory AuthFormState.fromJson(Map<String, dynamic> json) =>
      _$AuthFormStateFromJson(json);

  bool get isFormValid =>
      emailError == null &&
      passwordError == null &&
      (name.isEmpty || nameError == null);
}
