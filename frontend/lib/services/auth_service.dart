import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

/// Real Firebase Authentication service.
/// Replaces the old mock/local login (any email + 6-char password).
/// Requires Email/Password sign-in enabled in the Firebase console
/// (Authentication -> Sign-in method -> Email/Password).
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  UserModel? _mapUser(User? user) {
    if (user == null) return null;
    return UserModel(
      id: user.uid,
      fullName: user.displayName ?? _nameFromEmail(user.email ?? ''),
      email: user.email ?? '',
    );
  }

  String _nameFromEmail(String email) {
    final nameStr = email.split('@').first;
    if (nameStr.isEmpty) return 'User';
    return nameStr[0].toUpperCase() + nameStr.substring(1);
  }

  Stream<UserModel?> get authStateChanges =>
      _auth.authStateChanges().map(_mapUser);

  UserModel? getCurrentUser() {
    return _mapUser(_auth.currentUser);
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = _mapUser(credential.user);
    if (user == null) throw Exception('Login failed. Please try again.');
    return user;
  }

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await credential.user?.updateDisplayName(fullName);
    await credential.user?.reload();
    final user = _mapUser(_auth.currentUser);
    if (user == null) throw Exception('Registration failed. Please try again.');
    return user;
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<UserModel> updateDisplayName(String fullName) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No user logged in.');
    await user.updateDisplayName(fullName);
    await user.reload();
    final updated = _mapUser(_auth.currentUser);
    if (updated == null) throw Exception('Profile update failed.');
    return updated;
  }

  Future<void> changePassword(String newPassword) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No user logged in.');
    await user.updatePassword(newPassword);
  }
}
