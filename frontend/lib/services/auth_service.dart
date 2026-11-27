import 'package:cloud_firestore/cloud_firestore.dart';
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
      photoUrl: user.photoURL,
    );
  }

  String _nameFromEmail(String email) {
    final nameStr = email.split('@').first;
    if (nameStr.isEmpty) return 'User';
    return nameStr[0].toUpperCase() + nameStr.substring(1);
  }

  Future<void> _syncProfileDoc({
    String? fullName,
    String? email,
    String? photoUrl,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      final data = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (fullName != null) data['fullName'] = fullName;
      if (email != null) data['email'] = email;
      if (photoUrl != null) data['photoUrl'] = photoUrl;
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(data, SetOptions(merge: true));
    } catch (_) {}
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
    try {
      await credential.user?.sendEmailVerification();
    } catch (_) {}
    await credential.user?.reload();
    final user = _mapUser(_auth.currentUser);
    if (user == null) throw Exception('Registration failed. Please try again.');
    await _syncProfileDoc(fullName: fullName, email: email);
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
    await _syncProfileDoc(fullName: fullName);
    return updated;
  }

  Future<void> updateEmailAddress(String newEmail) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No user logged in.');
    await user.verifyBeforeUpdateEmail(newEmail);
  }

  Future<void> reauthenticate(String password) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No user logged in.');
    final email = user.email;
    if (email == null || email.isEmpty) {
      throw Exception('No email on this account.');
    }
    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );
    await user.reauthenticateWithCredential(credential);
  }

  bool get isEmailVerified {
    try {
      return _auth.currentUser?.emailVerified ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> sendVerificationEmail() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No user logged in.');
    await user.sendEmailVerification();
  }

  Future<UserModel?> reloadCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    await user.reload();
    return _mapUser(_auth.currentUser);
  }

  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No user logged in.');
    final uid = user.uid;
    try {
      final diagnoses = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('diagnoses')
          .get();
      if (diagnoses.docs.isNotEmpty) {
        final batch = FirebaseFirestore.instance.batch();
        for (final doc in diagnoses.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }
    } catch (_) {}
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).delete();
    } catch (_) {}
    await user.delete();
  }

  Future<UserModel> updatePhotoUrl(String photoUrl) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No user logged in.');
    await user.updatePhotoURL(photoUrl);
    await user.reload();
    final updated = _mapUser(_auth.currentUser);
    if (updated == null) throw Exception('Profile update failed.');
    await _syncProfileDoc(photoUrl: photoUrl);
    return updated;
  }
}
