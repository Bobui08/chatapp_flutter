// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'call_history_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$callHistoryServiceHash() =>
    r'3f34264c724e72b58d775c7389046ee44e39ebce';

/// See also [callHistoryService].
@ProviderFor(callHistoryService)
final callHistoryServiceProvider =
    AutoDisposeProvider<CallHistoryService>.internal(
      callHistoryService,
      name: r'callHistoryServiceProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$callHistoryServiceHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CallHistoryServiceRef = AutoDisposeProviderRef<CallHistoryService>;
String _$callHistoryHash() => r'2c9ea677574f85d415d781e8f9f345c75cf945f0';

/// See also [callHistory].
@ProviderFor(callHistory)
final callHistoryProvider =
    AutoDisposeStreamProvider<List<CallHistoryModel>>.internal(
      callHistory,
      name: r'callHistoryProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$callHistoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CallHistoryRef = AutoDisposeStreamProviderRef<List<CallHistoryModel>>;
String _$filteredCallHistoryHash() =>
    r'125bd7857073283c0d8216f9af615ddf47d746a9';

/// See also [filteredCallHistory].
@ProviderFor(filteredCallHistory)
final filteredCallHistoryProvider =
    AutoDisposeProvider<List<CallHistoryModel>>.internal(
      filteredCallHistory,
      name: r'filteredCallHistoryProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$filteredCallHistoryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FilteredCallHistoryRef = AutoDisposeProviderRef<List<CallHistoryModel>>;
String _$usersForCallHash() => r'cc9a43e76936bbda237d90949ee1594dc0f4a25f';

/// See also [usersForCall].
@ProviderFor(usersForCall)
final usersForCallProvider =
    AutoDisposeStreamProvider<List<UserModel>>.internal(
      usersForCall,
      name: r'usersForCallProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$usersForCallHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef UsersForCallRef = AutoDisposeStreamProviderRef<List<UserModel>>;
String _$callHistorySearchQueryHash() =>
    r'5efeb36e3494e1b3132f00d7226b06bd3ba49ef7';

/// See also [CallHistorySearchQuery].
@ProviderFor(CallHistorySearchQuery)
final callHistorySearchQueryProvider =
    AutoDisposeNotifierProvider<CallHistorySearchQuery, String>.internal(
      CallHistorySearchQuery.new,
      name: r'callHistorySearchQueryProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$callHistorySearchQueryHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$CallHistorySearchQuery = AutoDisposeNotifier<String>;
String _$callHistoryFilterHash() => r'87684f613a4941212e28c933d84a07a8f3af2ea9';

/// See also [CallHistoryFilter].
@ProviderFor(CallHistoryFilter)
final callHistoryFilterProvider =
    AutoDisposeNotifierProvider<CallHistoryFilter, CallFilter>.internal(
      CallHistoryFilter.new,
      name: r'callHistoryFilterProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$callHistoryFilterHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$CallHistoryFilter = AutoDisposeNotifier<CallFilter>;
String _$selectionModeHash() => r'3e0ad13b026348f083db2371a3b7f641773e9fb7';

/// See also [SelectionMode].
@ProviderFor(SelectionMode)
final selectionModeProvider =
    AutoDisposeNotifierProvider<SelectionMode, bool>.internal(
      SelectionMode.new,
      name: r'selectionModeProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$selectionModeHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$SelectionMode = AutoDisposeNotifier<bool>;
String _$selectedCallsHash() => r'e41affadb456ba59db38a5dedda1deb7409fb5d7';

/// See also [SelectedCalls].
@ProviderFor(SelectedCalls)
final selectedCallsProvider =
    AutoDisposeNotifierProvider<SelectedCalls, Set<String>>.internal(
      SelectedCalls.new,
      name: r'selectedCallsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$selectedCallsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$SelectedCalls = AutoDisposeNotifier<Set<String>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
