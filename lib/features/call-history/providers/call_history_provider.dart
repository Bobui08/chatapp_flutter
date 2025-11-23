import 'package:chatapp_flutter/models/call_history_model.dart';
import 'package:chatapp_flutter/data/locals/local_storage_service.dart';
import 'package:chatapp_flutter/features/call-history/services/call_history_service.dart';
import 'package:chatapp_flutter/models/user_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'call_history_provider.g.dart';

// Service provider
@riverpod
CallHistoryService callHistoryService(CallHistoryServiceRef ref) {
  return CallHistoryService();
}

// Call history stream provider
@riverpod
Stream<List<CallHistoryModel>> callHistory(CallHistoryRef ref) {
  final service = ref.watch(callHistoryServiceProvider);
  return service.getCallHistory();
}

// Search query provider
@riverpod
class CallHistorySearchQuery extends _$CallHistorySearchQuery {
  @override
  String build() => '';

  void update(String query) => state = query;
}

// Filter type provider
enum CallFilter { all, missed, outgoing, incoming, video }

@riverpod
class CallHistoryFilter extends _$CallHistoryFilter {
  @override
  CallFilter build() {
    final prefs = ref.watch(localStorageServiceProvider);
    final savedIndex = prefs.getCallHistoryFilter();
    return CallFilter.values[savedIndex];
  }

  void update(CallFilter filter) {
    state = filter;
    ref.read(localStorageServiceProvider).saveCallHistoryFilter(filter.index);
  }
}

// Filtered call history provider
@riverpod
List<CallHistoryModel> filteredCallHistory(FilteredCallHistoryRef ref) {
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
}

// Selection mode provider
@riverpod
class SelectionMode extends _$SelectionMode {
  @override
  bool build() => false;

  void toggle() => state = !state;
  void set(bool value) => state = value;
}

// Selected items provider
@riverpod
class SelectedCalls extends _$SelectedCalls {
  @override
  Set<String> build() => {};

  void toggle(String id) {
    if (state.contains(id)) {
      state = {...state}..remove(id);
    } else {
      state = {...state, id};
    }
  }

  void clear() => state = {};

  void selectAll(List<String> ids) => state = Set.from(ids);
}

// Users for new call provider
@riverpod
Stream<List<UserModel>> usersForCall(UsersForCallRef ref) {
  final service = ref.watch(callHistoryServiceProvider);
  return service.getUsersForCall();
}
