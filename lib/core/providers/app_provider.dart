import 'dart:async';

import 'package:chatapp_flutter/data/locals/local_storage_service.dart';
import 'package:chatapp_flutter/models/chat_model.dart';
import 'package:chatapp_flutter/models/message_request_model.dart';
import 'package:chatapp_flutter/models/user_model.dart';
import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ---------------AUTH STATE------------------------
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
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
    StateNotifierProvider.autoDispose<
      UserNotifier,
      AsyncValue<List<UserModel>>
    >((ref) {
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
    StateNotifierProvider.autoDispose<
      RequestNotifier,
      AsyncValue<List<MessageRequestModel>>
    >((ref) {
      final chatService = ref.watch(chatServiceProvider);
      return RequestNotifier(chatService);
    });

// ---------------AUTO REFRESH ON AUTH CHANGE------------------------
final autoRefreshProvider = Provider.autoDispose<void>((ref) {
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
  final LocalStorageService _sharedPrefs;
  StreamSubscription<List<ChatModel>>? _subscription;

  ChatsNotifier(this._chatService, this._sharedPrefs)
    : super(const AsyncLoading()) {
    _init();
  }

  void _init() {
    final cachedChats = _sharedPrefs.getCachedChats();
    if (cachedChats != null && cachedChats.isNotEmpty) {
      state = AsyncValue.data(cachedChats);
    }

    _subscription?.cancel();
    _subscription = _chatService.getUserChats().listen(
      (chats) {
        chats.sort((a, b) {
          if (a.lastMessageTime == null && b.lastMessageTime == null) return 0;
          if (a.lastMessageTime == null) return 1;
          if (b.lastMessageTime == null) return -1;

          return b.lastMessageTime.compareTo(a.lastMessageTime);
        });

        state = AsyncValue.data(chats);
        _sharedPrefs.cacheRecentChats(chats);
      },
      onError: (error) {
        if (state.value == null || state.value!.isEmpty) {
          state = AsyncValue.error(error, StackTrace.current);
        }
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
    StateNotifierProvider.autoDispose<
      ChatsNotifier,
      AsyncValue<List<ChatModel>>
    >((ref) {
      final chatService = ref.watch(chatServiceProvider);
      final sharedPrefs = ref.watch(localStorageServiceProvider);
      return ChatsNotifier(chatService, sharedPrefs);
    });

final chatProvider = Provider.autoDispose
    .family<AsyncValue<ChatModel?>, String>((ref, chatId) {
      final chatsAsync = ref.watch(chatsProvider);
      return chatsAsync.when(
        data: (chats) {
          final chat = chats.firstWhere(
            (c) => c.chatId == chatId,
            orElse: () => ChatModel(
              chatId: chatId,
              participants: [],
              lastMessage: '',
              lastSenderId: '',
              lastMessageTime: DateTime.now(),
            ),
          );
          if (chat.participants.isEmpty) return const AsyncValue.data(null);
          return AsyncValue.data(chat);
        },
        error: (err, stack) => AsyncValue.error(err, stack),
        loading: () => const AsyncLoading(),
      );
    });

// ---------------SEARCH------------------------
final searchQueryProvider = StateProvider.autoDispose<String>((ref) {
  return '';
});

final filteredUsersProvider = Provider.autoDispose<AsyncValue<List<UserModel>>>(
  (ref) {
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
  },
);

// ---------------TYPING INDICATOR------------------------
class TypingNotifier extends StateNotifier<Map<String, bool>> {
  final ChatService _chatService;
  StreamSubscription<Map<String, bool>>? _subscription;
  final String chatId;

  TypingNotifier(this._chatService, this.chatId) : super({}) {
    _listenToTypingStatus();
  }

  void _listenToTypingStatus() {
    if (chatId.isEmpty) return;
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

final typingProvider = StateNotifierProvider.autoDispose
    .family<TypingNotifier, Map<String, bool>, String>((ref, chatId) {
      final chatService = ref.watch(chatServiceProvider);
      return TypingNotifier(chatService, chatId);
    });
