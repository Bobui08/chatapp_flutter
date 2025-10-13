import 'package:chatapp_flutter/features/call-history/model/call_history_model.dart';
import 'package:chatapp_flutter/features/call-history/services/call_history_service.dart';
import 'package:chatapp_flutter/features/chat/model/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Service provider
final callHistoryServiceProvider = Provider((ref) => CallHistoryService());

// Call history stream provider
final callHistoryProvider = StreamProvider<List<CallHistoryModel>>((ref) {
  final service = ref.watch(callHistoryServiceProvider);
  return service.getCallHistory();
});

// Search query provider
final callHistorySearchQueryProvider = StateProvider<String>((ref) => '');

// Filter type provider
enum CallFilter { all, missed, outgoing, incoming, video }

final callHistoryFilterProvider = StateProvider<CallFilter>(
  (ref) => CallFilter.all,
);

// Filtered call history provider
final filteredCallHistoryProvider = Provider<List<CallHistoryModel>>((ref) {
  final callHistory = ref.watch(callHistoryProvider).value ?? [];
  final searchQuery = ref.watch(callHistorySearchQueryProvider).toLowerCase();
  final filter = ref.watch(callHistoryFilterProvider);

  var filtered = callHistory;

  // Apply search filter
  if (searchQuery.isNotEmpty) {
    filtered = filtered.where((call) {
      return call.otherUserName?.toLowerCase().contains(searchQuery) ?? false;
    }).toList();
  }

  // Apply call type filter
  switch (filter) {
    case CallFilter.missed:
      filtered = filtered.where((call) => call.isMissed).toList();
      break;
    case CallFilter.outgoing:
      filtered = filtered.where((call) => call.isOutgoing).toList();
      break;
    case CallFilter.incoming:
      filtered = filtered.where((call) => !call.isOutgoing).toList();
      break;
    case CallFilter.video:
      filtered = filtered.where((call) => call.isVideoCall).toList();
      break;
    case CallFilter.all:
      break;
  }

  return filtered;
});

// Selection mode provider
final selectionModeProvider = StateProvider<bool>((ref) => false);

// Selected items provider
final selectedCallsProvider = StateProvider<Set<String>>((ref) => {});

// Users for new call provider
final usersForCallProvider = StreamProvider<List<UserModel>>((ref) {
  final service = ref.watch(callHistoryServiceProvider);
  return service.getUsersForCall();
});

