import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mixin to handle typing indicator logic
/// This mixin provides typing indicator functionality for chat screens
mixin TypingHandlerMixin<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  Timer? typingTimer;
  bool isCurrentlyTyping = false;
  bool isTextFieldFocused = false;
  Timer? typingDebounceTimer;

  /// Get the chat ID for the typing indicator
  String get chatId;

  /// Get the typing provider for the chat
  AutoDisposeStateNotifierProvider<dynamic, Map<String, bool>>
  get typingProviderFamily;

  /// Handle text change in the message input field
  void handleTextChange(String text) {
    // cancel previous timer if exists
    typingDebounceTimer?.cancel();

    if (text.trim().isNotEmpty && isTextFieldFocused) {
      if (!isCurrentlyTyping) {
        isCurrentlyTyping = true;
        ref.read(typingProviderFamily.notifier).setTyping(true);
      }
      // set timer to stop typing after 2 seconds of no typing
      typingDebounceTimer = Timer(const Duration(seconds: 2), () {
        handleTypingStop();
      });
    } else {
      handleTypingStop();
    }
  }

  /// Handle typing start
  void handleTypingStart() {
    if (!isCurrentlyTyping) {
      isCurrentlyTyping = true;
      ref.read(typingProviderFamily.notifier).setTyping(true);
    }

    // cancel any existing timer
    typingTimer?.cancel();
  }

  /// Handle typing stop
  void handleTypingStop() {
    if (isCurrentlyTyping) {
      isCurrentlyTyping = false;
      ref.read(typingProviderFamily.notifier).setTyping(false);
    }
    typingTimer?.cancel();
  }

  /// Handle text field focus
  void handleTextFieldFocus(TextEditingController controller) {
    isTextFieldFocused = true;
    if (controller.text.trim().isNotEmpty) {
      handleTypingStart();
    }
  }

  /// Handle text field unfocus
  void handleTextFieldUnfocus() {
    isTextFieldFocused = false;
    handleTypingStop();
  }

  /// Dispose typing resources
  void disposeTypingResources() {
    typingTimer?.cancel();
    typingDebounceTimer?.cancel();
    if (isCurrentlyTyping) {
      ref.read(typingProviderFamily.notifier).setTyping(false);
    }
  }
}
