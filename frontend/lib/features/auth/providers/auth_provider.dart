import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/user_model.dart';
import '../../../services/auth_service.dart';

/// Auth state with the Provider package (ChangeNotifier).
/// Single source of truth for login state across the app.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  StreamSubscription<UserModel?>? _subscription;

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;
  String? _profileNotice;
  bool _needsReauth = false;
  bool _isGuest = false;

  static const String _guestKey = 'guest_mode';

  AuthProvider() {
    _user = _authService.getCurrentUser();
    _subscription = _authService.authStateChanges.listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  UserModel? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isGuest => _isGuest;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get profileNotice => _profileNotice;
  bool get needsReauth => _needsReauth;

  Future<void> loadGuestMode() async {
    final prefs = await SharedPreferences.getInstance();
    _isGuest = prefs.getBool(_guestKey) ?? false;
    notifyListeners();
  }

  Future<void> continueAsGuest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_guestKey, true);
    _isGuest = true;
    notifyListeners();
  }

  Future<void> _clearGuestMode() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_guestKey);
    _isGuest = false;
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _user = await _authService.login(email: email, password: password);
      await _clearGuestMode();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = _friendlyError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String fullName, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _user = await _authService.register(
        fullName: fullName,
        email: email,
        password: password,
      );
      await _clearGuestMode();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = _friendlyError(e);
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    await _authService.logout();
    await _clearGuestMode();
    _user = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.sendPasswordResetEmail(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = _friendlyError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    String? email,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _profileNotice = null;
    _needsReauth = false;
    notifyListeners();
    final ok = await _applyProfileUpdate(
      fullName: fullName,
      email: email,
    );
    _isLoading = false;
    notifyListeners();
    return ok;
  }

  Future<bool> reauthenticateAndUpdateProfile({
    required String fullName,
    String? email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _profileNotice = null;
    _needsReauth = false;
    notifyListeners();
    try {
      await _authService.reauthenticate(password);
    } catch (e) {
      _isLoading = false;
      _errorMessage = _friendlyError(e);
      _needsReauth = false;
      notifyListeners();
      return false;
    }
    final ok = await _applyProfileUpdate(
      fullName: fullName,
      email: email,
    );
    _isLoading = false;
    notifyListeners();
    return ok;
  }

  Future<bool> _applyProfileUpdate({
    required String fullName,
    String? email,
  }) async {
    try {
      final current = _user;
      if (current == null) {
        _errorMessage = 'No user logged in.';
        return false;
      }
      final emailChanged =
          email != null && email.isNotEmpty && email != current.email;
      if (fullName != current.fullName) {
        _user = await _authService.updateDisplayName(fullName);
      }
      if (emailChanged) {
        await _authService.updateEmailAddress(email);
        _profileNotice =
            'Verification link sent to $email. Confirm it to complete the email change.';
      }
      notifyListeners();
      return true;
    } catch (e) {
      final message = e.toString();
      if (message.contains('requires-recent-login')) {
        _needsReauth = true;
        _errorMessage = 'Please enter your current password to continue.';
      } else {
        _errorMessage = _friendlyError(e);
      }
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePhotoUrl(String photoUrl) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _user = await _authService.updatePhotoUrl(photoUrl);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = _friendlyError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> changePassword(String newPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.changePassword(newPassword);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = _friendlyError(e);
      notifyListeners();
      return false;
    }
  }

  String _friendlyError(Object e) {
    final message = e.toString();
    if (message.contains('user-not-found')) {
      return 'No account found with this email.';
    }
    if (message.contains('wrong-password') ||
        message.contains('invalid-credential')) {
      return 'Wrong password. Please try again.';
    }
    if (message.contains('email-already-in-use')) {
      return 'This email is already registered. Please login.';
    }
    if (message.contains('weak-password')) {
      return 'Password is too weak. Use at least 6 characters.';
    }
    if (message.contains('invalid-email')) {
      return 'Please enter a valid email address.';
    }
    if (message.contains('network-request-failed')) {
      return 'No internet connection. Please check and try again.';
    }
    if (message.contains('requires-recent-login')) {
      return 'Please login again, then try this.';
    }
    return 'Something went wrong. Please try again.';
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
