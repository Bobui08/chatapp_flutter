import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_list_model.freezed.dart';
part 'user_list_model.g.dart';

@freezed
sealed class UserListTileState with _$UserListTileState {
  const factory UserListTileState({
    @Default(false) bool isLoading,
    String? requestStatus,
    @Default(false) bool areFriends,
    @Default(false) bool isRequestSender,
    String? pendingRequestId,
  }) = _UserListTileState;

  factory UserListTileState.fromJson(Map<String, dynamic> json) =>
      _$UserListTileStateFromJson(json);
}
