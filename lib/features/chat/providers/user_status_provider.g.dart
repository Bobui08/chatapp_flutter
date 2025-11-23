// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_status_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$userStatusHash() => r'1c61088423959c4c3c61acbc31d5acc3827a2ed3';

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

/// See also [userStatus].
@ProviderFor(userStatus)
const userStatusProvider = UserStatusFamily();

/// See also [userStatus].
class UserStatusFamily extends Family<AsyncValue<bool>> {
  /// See also [userStatus].
  const UserStatusFamily();

  /// See also [userStatus].
  UserStatusProvider call(String uid) {
    return UserStatusProvider(uid);
  }

  @override
  UserStatusProvider getProviderOverride(
    covariant UserStatusProvider provider,
  ) {
    return call(provider.uid);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'userStatusProvider';
}

/// See also [userStatus].
class UserStatusProvider extends AutoDisposeStreamProvider<bool> {
  /// See also [userStatus].
  UserStatusProvider(String uid)
    : this._internal(
        (ref) => userStatus(ref as UserStatusRef, uid),
        from: userStatusProvider,
        name: r'userStatusProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$userStatusHash,
        dependencies: UserStatusFamily._dependencies,
        allTransitiveDependencies: UserStatusFamily._allTransitiveDependencies,
        uid: uid,
      );

  UserStatusProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.uid,
  }) : super.internal();

  final String uid;

  @override
  Override overrideWith(Stream<bool> Function(UserStatusRef provider) create) {
    return ProviderOverride(
      origin: this,
      override: UserStatusProvider._internal(
        (ref) => create(ref as UserStatusRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        uid: uid,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<bool> createElement() {
    return _UserStatusProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is UserStatusProvider && other.uid == uid;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, uid.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin UserStatusRef on AutoDisposeStreamProviderRef<bool> {
  /// The parameter `uid` of this provider.
  String get uid;
}

class _UserStatusProviderElement extends AutoDisposeStreamProviderElement<bool>
    with UserStatusRef {
  _UserStatusProviderElement(super.provider);

  @override
  String get uid => (origin as UserStatusProvider).uid;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
