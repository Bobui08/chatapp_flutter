import 'package:chatapp_flutter/models/auth_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_form_provider.g.dart';

@riverpod
class AuthForm extends _$AuthForm {
  @override
  AuthFormState build() => AuthFormState();

  void togglePasswordVisibility() {
    state = state.copyWith(isPasswordHidden: !state.isPasswordHidden);
  }

  void updateName(String name) {
    String? nameError;
    if (name.isNotEmpty && name.length < 6) {
      nameError = "Provide your full name";
    }
    state = state.copyWith(name: name, nameError: nameError);
  }

  void updateEmail(String email) {
    String? emailError;
    if (email.isNotEmpty &&
        !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      emailError = 'Enter a valid email';
    }
    state = state.copyWith(email: email, emailError: emailError);
  }

  void updatePassword(String password) {
    String? passwordError;
    if (password.isNotEmpty) {
      if (password.length < 8) {
        passwordError = 'Password must be at least 8 characters';
      } else if (!RegExp(r'(?=.*[A-Z])').hasMatch(password)) {
        passwordError = 'Password must contain at least one uppercase letter';
      } else if (!RegExp(r'(?=.*[0-9])').hasMatch(password)) {
        passwordError = 'Password must contain at least one number';
      } else if (!RegExp(r'(?=.*[!@#\$&*~])').hasMatch(password)) {
        passwordError = 'Password must contain at least one special character';
      }
    }
    state = state.copyWith(password: password, passwordError: passwordError);
  }

  void setLoading(bool isLoading) {
    state = state.copyWith(isLoading: isLoading);
  }
}
