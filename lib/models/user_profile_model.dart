import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile_model.freezed.dart';
part 'user_profile_model.g.dart';

@freezed
sealed class ProfileState with _$ProfileState {
  const factory ProfileState({
    String? userId,
    String? name,
    String? email,
    String? photoURL,
    @Default(false) bool isLoading,
    @Default(false) bool isUpLoading,
    DateTime? createdAt,
    String? error,
  }) = _ProfileState;

  factory ProfileState.fromJson(Map<String, dynamic> json) =>
      _$ProfileStateFromJson(json);
}
