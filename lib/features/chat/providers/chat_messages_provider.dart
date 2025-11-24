import 'dart:async';

import 'package:chatapp_flutter/features/chat/services/chat_service.dart';
import 'package:chatapp_flutter/models/message_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'chat_messages_provider.g.dart';

@riverpod
class ChatMessagesNotifier extends _$ChatMessagesNotifier {
  StreamSubscription<List<MessageModel>>? _subscription;
  List<MessageModel> _loadedMessages = [];
  bool _isLoadingMore = false;
  bool _hasMore = true;

  @override
  Stream<List<MessageModel>> build(String chatId) {
    _subscription?.cancel();
    final chatService = ref.read(chatServiceProvider);

    final stream = chatService.getChatMessages(chatId, limit: 20);

    _subscription = stream.listen((newMessages) {
      state = AsyncValue.data(_mergeMessages(newMessages));
    });

    ref.onDispose(() {
      _subscription?.cancel();
    });

    return stream;
  }

  List<MessageModel> _mergeMessages(List<MessageModel> newMessages) {
    final Map<String, MessageModel> messageMap = {};

    for (var msg in _loadedMessages) {
      messageMap[msg.messageId] = msg;
    }

    for (var msg in newMessages) {
      messageMap[msg.messageId] = msg;
    }

    final mergedList = messageMap.values.toList()
      ..sort((a, b) {
        if (a.timestamp == null) return 1;
        if (b.timestamp == null) return -1;
        return b.timestamp!.compareTo(a.timestamp!);
      });

    return mergedList;
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;

    try {
      final chatService = ref.read(chatServiceProvider);

      if (state.value == null || state.value!.isEmpty) {
        _isLoadingMore = false;
        return;
      }

      final currentMessages = state.value!;
      final lastMessage = currentMessages.last;

      final olderMessages = await chatService.fetchOlderMessages(
        chatId,
        limit: 20,
        startAfter: lastMessage.timestamp,
      );

      if (olderMessages.isEmpty) {
        _hasMore = false;
      } else {
        _loadedMessages.addAll(olderMessages);

        state = AsyncValue.data(_mergeMessages(state.value ?? []));
      }
    } catch (e) {
      print("Error loading more messages: $e");
    } finally {
      _isLoadingMore = false;
    }
  }

  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
}
