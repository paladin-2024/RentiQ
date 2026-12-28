class User {
  const User({required this.id, required this.fullName, required this.email, required this.phone, this.companyName});
  final int id;
  final String fullName;
  final String email;
  final String phone;

  /// Null for renters.
  final String? companyName;

  bool get isCompany => companyName != null;
}

enum City { goma, kinshasa }

class Registration {
  const Registration({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
    this.companyName,
    this.companyCity,
  });
  final String fullName;
  final String email;
  final String phone;
  final String password;
  final String? companyName;
  final City? companyCity;
}

abstract interface class AuthRepository {
  /// The signed-in user saved on this device, if any. Works offline.
  Future<User?> restore();
  Future<User> signIn(String email, String password);
  Future<User> register(Registration registration);
  Future<void> signOut();

  /// Called when the server no longer accepts the saved session.
  set onSessionExpired(void Function() callback);
}
