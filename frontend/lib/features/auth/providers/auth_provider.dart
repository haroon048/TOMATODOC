import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/user_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/otp_service.dart';
import '../../../services/storage_service.dart';

class AuthProvider extends ChangeNotifier with WidgetsBindingObserver {
  final AuthService _authService = AuthService();
  final OtpService _otpService = OtpService();
  StreamSubscription<UserModel?>? _subscription;

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;
  String? _otpErrorCode;
  String? _profileNotice;
  String? _pendingEmail;
  bool _needsReauth = false;
  bool _isGuest = false;

  static const String _guestKey = 'guest_mode';
  static const String _pendingEmailKey = 'pending_email_change';

  AuthProvider() {
    _user = _authService.getCurrentUser();
    _subscription = _authService.authStateChanges.listen((user) {
      _user = user;
      notifyListeners();
    });
    WidgetsBinding.instance.addObserver(this);
    _loadPendingEmail();
  }

  UserModel? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isGuest => _isGuest;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get otpErrorCode => _otpErrorCode;
  String? get profileNotice => _profileNotice;
  bool get needsReauth => _needsReauth;
  String? get pendingEmail => _pendingEmail;
  bool get hasPendingEmailChange => _pendingEmail != null;
  bool get isEmailVerified => _authService.isEmailVerified;

  Future<void> _loadPendingEmail() async {
    final prefs = await SharedPreferences.getInstance();
    _pendingEmail = prefs.getString(_pendingEmailKey);
    if (_pendingEmail != null) notifyListeners();
  }

  Future<void> _setPendingEmail(String? email) async {
    _pendingEmail = email;
    final prefs = await SharedPreferences.getInstance();
    if (email == null) {
      await prefs.remove(_pendingEmailKey);
    } else {
      await prefs.setString(_pendingEmailKey, email);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      reloadUser();
    }
  }

  Future<void> reloadUser() async {
    try {
      final reloaded = await _authService.reloadCurrentUser();
      if (reloaded == null) return;
      final changed = reloaded.email != _user?.email;
      _user = reloaded;
      if (_pendingEmail != null && _pendingEmail == reloaded.email) {
        await _setPendingEmail(null);
      }
      if (changed) notifyListeners();
    } catch (_) {}
  }

  Future<bool> sendVerificationCode(String email) async {
    _isLoading = true;
    _errorMessage = null;
    _otpErrorCode = null;
    notifyListeners();
    try {
      await _otpService.sendCode(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } on OtpException catch (e) {
      _isLoading = false;
      _errorMessage = e.message;
      _otpErrorCode = e.code;
      notifyListeners();
      return false;
    } catch (_) {
      _isLoading = false;
      _errorMessage = 'Something went wrong. Please try again.';
      _otpErrorCode = 'general';
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifyEmailCode(String email, String code) async {
    _isLoading = true;
    _errorMessage = null;
    _otpErrorCode = null;
    notifyListeners();
    try {
      await _otpService.verifyCode(email, code);
      _isLoading = false;
      notifyListeners();
      return true;
    } on OtpException catch (e) {
      _isLoading = false;
      _errorMessage = e.message;
      _otpErrorCode = e.code;
      notifyListeners();
      return false;
    } catch (_) {
      _isLoading = false;
      _errorMessage = 'Something went wrong. Please try again.';
      _otpErrorCode = 'general';
      notifyListeners();
      return false;
    }
  }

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
    await _setPendingEmail(null);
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
        await _setPendingEmail(email);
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

  Future<bool> deleteAccount({required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.reauthenticate(password);
    } catch (e) {
      _isLoading = false;
      _errorMessage = _friendlyError(e);
      notifyListeners();
      return false;
    }
    final uid = _user?.id;
    try {
      await _authService.deleteAccount();
    } catch (e) {
      _isLoading = false;
      _errorMessage = _friendlyError(e);
      notifyListeners();
      return false;
    }
    if (uid != null) {
      try {
        await StorageService().clearLocalHistoryForUser(uid);
      } catch (_) {}
    }
    await _clearGuestMode();
    await _setPendingEmail(null);
    _user = null;
    _isLoading = false;
    notifyListeners();
    return true;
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
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.dispose();
  }
}
