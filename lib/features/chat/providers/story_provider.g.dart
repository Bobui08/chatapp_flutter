// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'story_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$storiesHash() => r'344947a33bdd4a9c793f596f36f2d45b08045362';

/// Provider to get all stories grouped by user
///
/// Copied from [stories].
@ProviderFor(stories)
final storiesProvider = AutoDisposeStreamProvider<List<UserStories>>.internal(
  stories,
  name: r'storiesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$storiesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef StoriesRef = AutoDisposeStreamProviderRef<List<UserStories>>;
String _$myStoriesHash() => r'af4ff38da48d6d6022cc7acfa19defadbbe57583';

/// Provider to get current user's stories
///
/// Copied from [myStories].
@ProviderFor(myStories)
final myStoriesProvider = AutoDisposeStreamProvider<List<StoryModel>>.internal(
  myStories,
  name: r'myStoriesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$myStoriesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MyStoriesRef = AutoDisposeStreamProviderRef<List<StoryModel>>;
String _$storyServiceHash() => r'615fa222ddcafbe2ff08484203d57147806415f7';

/// See also [storyService].
@ProviderFor(storyService)
final storyServiceProvider = AutoDisposeProvider<StoryService>.internal(
  storyService,
  name: r'storyServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$storyServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef StoryServiceRef = AutoDisposeProviderRef<StoryService>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
