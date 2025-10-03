import 'dart:async';

import 'package:chatapp_flutter/features/chat/model/chat_model.dart';
import 'package:chatapp_flutter/features/chat/model/message_request_model.dart';
import 'package:chatapp_flutter/features/chat/model/user_model.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ---------------AUTH STATE------------------------
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// ---------------CHAT SERVICE------------------------
final chatServiceProvider = Provider<ChatService>((ref) {
  return ChatService();
});

// ---------------USER LIST TILE STATE------------------------
class UserNotifier extends StateNotifier<AsyncValue<List<UserModel>>> {
  final ChatService _chatService;
  StreamSubscription<List<UserModel>>? _subscription;
  UserNotifier(this._chatService) : super(const AsyncLoading()) {
    _init();
  }

  void _init() {
    _subscription?.cancel();
    _subscription = _chatService.getAllUsers().listen(
      (users) {
        state = AsyncValue.data(users);
      },
      onError: (error) {
        state = AsyncValue.error(error, StackTrace.current);
      },
    );
  }

  void refresh() {
    _init();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final usersProvider =
    StateNotifierProvider<UserNotifier, AsyncValue<List<UserModel>>>((ref) {
      final chatService = ref.watch(chatServiceProvider);
      return UserNotifier(chatService);
    });

// ---------------REQUEST------------------------

class RequestNotifier
    extends StateNotifier<AsyncValue<List<MessageRequestModel>>> {
  final ChatService _chatService;
  StreamSubscription<List<MessageRequestModel>>? _subscription;
  RequestNotifier(this._chatService) : super(const AsyncLoading()) {
    _init();
  }

  void _init() {
    _subscription?.cancel();
    _subscription = _chatService.getPendingRequest().listen(
      (requests) {
        state = AsyncValue.data(requests);
      },
      onError: (error) {
        state = AsyncValue.error(error, StackTrace.current);
      },
    );
  }

  Future<void> acceptRequest(String requestId, String senderId) async {
    final result = await _chatService.acceptMessageRequest(requestId, senderId);
    if (result == 'success') {
      _init();
    }
  }

  Future<void> rejectRequest(String requestId) async {
    final result = await _chatService.rejectMessageRequest(requestId);
    if (result == 'success') {
      _init();
    }
  }

  void refresh() {
    _init();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final requestsProvider =
    StateNotifierProvider<
      RequestNotifier,
      AsyncValue<List<MessageRequestModel>>
    >((ref) {
      final chatService = ref.watch(chatServiceProvider);
      return RequestNotifier(chatService);
    });

// ---------------AUTO REFRESH ON AUTH CHANGE------------------------
final autoRefreshProvider = Provider<void>((ref) {
  ref.listen<AsyncValue<User?>>(authStateProvider, (prev, next) {
    next.whenData((user) {
      if (user != null) {
        Future.delayed(Duration(milliseconds: 500), () {
          ref.invalidate(usersProvider);
          ref.invalidate(requestsProvider);
        });
      }
    });
  });
});

// ---------------CHAT------------------------
class ChatsNotifier extends StateNotifier<AsyncValue<List<ChatModel>>> {
  final ChatService _chatService;
  StreamSubscription<List<ChatModel>>? _subscription;
  ChatsNotifier(this._chatService) : super(const AsyncLoading()) {
    _init();
  }
  void _init() {
    _subscription?.cancel();
    _subscription = _chatService.getUserChats().listen(
      (chats) {
        state = AsyncValue.data(chats);
      },
      onError: (error) {
        state = AsyncValue.error(error, StackTrace.current);
      },
    );
  }

  void refresh() {
    _init();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final chatsProvider =
    StateNotifierProvider<ChatsNotifier, AsyncValue<List<ChatModel>>>((ref) {
      final chatService = ref.watch(chatServiceProvider);
      return ChatsNotifier(chatService);
    });

// ---------------SEARCH------------------------
final searchQueryProvider = StateProvider<String>((ref) {
  return '';
});

final filteredUsersProvider = Provider<AsyncValue<List<UserModel>>>((ref) {
  final users = ref.watch(usersProvider);
  final query = ref.watch(searchQueryProvider);
  return users.when(
    data: (users) {
      if (query.isEmpty) {
        return AsyncValue.data(users);
      }
      return AsyncValue.data(
        users.where((user) {
          return user.name!.toLowerCase().contains(query.toLowerCase()) ||
              user.email!.toLowerCase().contains(query.toLowerCase());
        }).toList(),
      );
    },
    error: (error, stackTrace) => AsyncValue.error(error, stackTrace),
    loading: () => const AsyncLoading(),
  );
});

// ---------------TYPING INDICATOR------------------------
class TypingNotifier extends StateNotifier<Map<String, bool>> {
  final ChatService _chatService;
  StreamSubscription<Map<String, bool>>? _subscription;
  final String chatId;

  TypingNotifier(this._chatService, this.chatId) : super({}) {
    _listenToTypingStatus();
  }

  void _listenToTypingStatus() {
    _subscription?.cancel();
    _subscription = _chatService
        .getTypingStatus(chatId)
        .listen(
          (typingStatus) {
            state = Map<String, bool>.from(typingStatus);
          },
          onError: (error) {
            state = {};
          },
        );
  }

  Future<void> setTyping(bool isTyping) async {
    await _chatService.setTypingStatus(chatId, isTyping);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final typingProvider =
    StateNotifierProvider.family<TypingNotifier, Map<String, bool>, String>((
      ref,
      chatId,
    ) {
      final chatService = ref.watch(chatServiceProvider);
      return TypingNotifier(chatService, chatId);
    });
