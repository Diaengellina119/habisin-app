class AppSession {
  const AppSession({
    this.userId,
    this.name,
    this.email,
    this.phone,
    this.photoPath,
    this.photoUrl,
    this.tokenExpired = false,
  });

  const AppSession.empty() : this();

  final int? userId;
  final String? name;
  final String? email;
  final String? phone;

  /// Salinan lokal foto profil di perangkat.
  final String? photoPath;

  /// URL foto profil di server, dipakai bila salinan lokal belum ada.
  final String? photoUrl;

  final bool tokenExpired;

  bool get isLoggedIn => userId != null;

  AppSession copyWith({
    int? userId,
    String? name,
    String? email,
    String? phone,
    String? photoPath,
    String? photoUrl,
    bool? tokenExpired,
  }) =>
      AppSession(
        userId: userId ?? this.userId,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        photoPath: photoPath ?? this.photoPath,
        photoUrl: photoUrl ?? this.photoUrl,
        tokenExpired: tokenExpired ?? this.tokenExpired,
      );
}
