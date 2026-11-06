class AppSession {
  const AppSession({
    this.userId,
    this.name,
    this.email,
    this.phone,
    this.photoPath,
    this.tokenExpired = false,
  });

  const AppSession.empty() : this();

  final int? userId;
  final String? name;
  final String? email;
  final String? phone;
  final String? photoPath;
  final bool tokenExpired;

  bool get isLoggedIn => userId != null;

  AppSession copyWith({
    int? userId,
    String? name,
    String? email,
    String? phone,
    String? photoPath,
    bool? tokenExpired,
  }) =>
      AppSession(
        userId: userId ?? this.userId,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        photoPath: photoPath ?? this.photoPath,
        tokenExpired: tokenExpired ?? this.tokenExpired,
      );
}
