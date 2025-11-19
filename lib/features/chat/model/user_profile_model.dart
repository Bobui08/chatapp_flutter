class ProfileState {
  final String? userId; // Add userId to track current user
  final String? name;
  final String? email;
  final String? photoURL;
  final bool? isLoading;
  final bool? isUpLoading;
  final DateTime? createdAt;
  final String? error;

  ProfileState({
    this.userId,
    this.name,
    this.email,
    this.photoURL,
    this.isLoading = false,
    this.isUpLoading = false,
    this.createdAt,
    this.error,
  });

  ProfileState copyWith({
    String? userId,
    String? name,
    String? email,
    String? photoURL,
    bool? isLoading,
    bool? isUpLoading,
    DateTime? createdAt,
    String? error,
  }) {
    return ProfileState(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      photoURL: photoURL ?? this.photoURL,
      isLoading: isLoading ?? this.isLoading,
      isUpLoading: isUpLoading ?? this.isUpLoading,
      createdAt: createdAt ?? this.createdAt,
      error: error,
    );
  }
}
