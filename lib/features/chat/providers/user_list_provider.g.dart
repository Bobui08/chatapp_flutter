// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_list_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$userListHash() => r'8fdf9cfe346a7e7191159a9d5869db7836218ffe';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$UserList
    extends BuildlessAutoDisposeNotifier<UserListTileState> {
  late final UserModel user;

  UserListTileState build(UserModel user);
}

/// See also [UserList].
@ProviderFor(UserList)
const userListProvider = UserListFamily();

/// See also [UserList].
class UserListFamily extends Family<UserListTileState> {
  /// See also [UserList].
  const UserListFamily();

  /// See also [UserList].
  UserListProvider call(UserModel user) {
    return UserListProvider(user);
  }

  @override
  UserListProvider getProviderOverride(covariant UserListProvider provider) {
    return call(provider.user);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'userListProvider';
}

/// See also [UserList].
class UserListProvider
    extends AutoDisposeNotifierProviderImpl<UserList, UserListTileState> {
  /// See also [UserList].
  UserListProvider(UserModel user)
    : this._internal(
        () => UserList()..user = user,
        from: userListProvider,
        name: r'userListProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$userListHash,
        dependencies: UserListFamily._dependencies,
        allTransitiveDependencies: UserListFamily._allTransitiveDependencies,
        user: user,
      );

  UserListProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.user,
  }) : super.internal();

  final UserModel user;

  @override
  UserListTileState runNotifierBuild(covariant UserList notifier) {
    return notifier.build(user);
  }

  @override
  Override overrideWith(UserList Function() create) {
    return ProviderOverride(
      origin: this,
      override: UserListProvider._internal(
        () => create()..user = user,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        user: user,
      ),
    );
  }

  @override
  AutoDisposeNotifierProviderElement<UserList, UserListTileState>
  createElement() {
    return _UserListProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is UserListProvider && other.user == user;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, user.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin UserListRef on AutoDisposeNotifierProviderRef<UserListTileState> {
  /// The parameter `user` of this provider.
  UserModel get user;
}

class _UserListProviderElement
    extends AutoDisposeNotifierProviderElement<UserList, UserListTileState>
    with UserListRef {
  _UserListProviderElement(super.provider);

  @override
  UserModel get user => (origin as UserListProvider).user;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
