import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../services/cloudinary_service.dart';
import '../../auth/providers/auth_provider.dart';

/// Dialog to change the logged-in user's display name.
class EditProfileDialog extends StatefulWidget {
  const EditProfileDialog({super.key});

  static Future<void> show(BuildContext context) async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => const EditProfileDialog(),
    );
  }

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  final ImagePicker _picker = ImagePicker();
  final CloudinaryService _cloudinaryService = CloudinaryService();
  bool _isSaving = false;
  bool _isUploading = false;
  bool _showPassword = false;
  String? _formError;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameController = TextEditingController(text: user?.fullName ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppColors.error : AppColors.success,
      ),
    );
  }

  Future<void> _pickPhoto(ImageSource source) async {
    Navigator.of(context).pop();
    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1024,
      );
      if (file == null || !mounted) return;
      setState(() => _isUploading = true);
      String? url;
      try {
        url = await _cloudinaryService.uploadImage(file);
      } finally {
        if (mounted) setState(() => _isUploading = false);
      }
      if (!mounted) return;
      if (url == null) {
        _showMessage(
          AppLocalizations.of(context).translate('edit_profile_photo_failed'),
          error: true,
        );
        return;
      }
      final auth = context.read<AuthProvider>();
      final ok = await auth.updatePhotoUrl(url);
      if (!mounted) return;
      if (ok) {
        _showMessage(
          AppLocalizations.of(context).translate('edit_profile_photo_updated'),
        );
      } else {
        _showMessage(
          auth.errorMessage ??
              AppLocalizations.of(context).translate('error_general'),
          error: true,
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      _showMessage(
        AppLocalizations.of(context).translate('edit_profile_photo_failed'),
        error: true,
      );
    }
  }

  void _choosePhotoSource() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(
                AppLocalizations.of(context).translate('btn_upload_gallery'),
              ),
              onTap: () => _pickPhoto(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(
                AppLocalizations.of(context).translate('btn_take_photo'),
              ),
              onTap: () => _pickPhoto(ImageSource.camera),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (name.isEmpty) {
      setState(
        () => _formError = AppLocalizations.of(context).translate('err_name_required'),
      );
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      setState(
        () => _formError = AppLocalizations.of(context).translate('err_email_invalid'),
      );
      return;
    }
    if (_showPassword && password.isEmpty) {
      setState(
        () => _formError = AppLocalizations.of(context).translate('err_password_required'),
      );
      return;
    }
    setState(() {
      _formError = null;
      _isSaving = true;
    });
    final emailChanged = user != null && email != user.email;
    final nameChanged = user != null && name != user.fullName;
    if (!emailChanged && !nameChanged) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      Navigator.of(context).pop();
      return;
    }
    final ok = _showPassword
        ? await auth.reauthenticateAndUpdateProfile(
            fullName: name,
            email: emailChanged ? email : null,
            password: password,
          )
        : await auth.updateProfile(
            fullName: name,
            email: emailChanged ? email : null,
          );
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (ok) {
      Navigator.of(context).pop();
      _showMessage(
        auth.profileNotice ?? AppLocalizations.of(context).translate('profile_updated'),
      );
      return;
    }
    if (auth.needsReauth && !_showPassword) {
      setState(() => _showPassword = true);
      return;
    }
    _showMessage(
      auth.errorMessage ?? AppLocalizations.of(context).translate('error_general'),
      error: true,
    );
  }

  String get _initial {
    final name = _nameController.text.trim();
    return name.isEmpty ? '' : name[0].toUpperCase();
  }

  InputDecoration _fieldDecoration({
    required String labelText,
    required IconData icon,
    required bool isDark,
  }) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: TextStyle(
        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
      ),
      prefixIcon: Icon(
        icon,
        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
      ),
      filled: true,
      fillColor:
          isDark ? AppColors.darkSurface : AppColors.primary.withValues(alpha: 0.06),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _avatar(String? photoUrl) {
    return ListenableBuilder(
      listenable: _nameController,
      builder: (context, _) {
        final initial = _initial;
        return GestureDetector(
          onTap: _isUploading ? null : _choosePhotoSource,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 76,
                height: 76,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: photoUrl == null
                      ? const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryDark],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  image: photoUrl != null
                      ? DecorationImage(
                          image: NetworkImage(photoUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: _isUploading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : photoUrl == null
                        ? (initial.isEmpty
                            ? const Icon(
                                Icons.person_rounded,
                                color: Colors.white,
                                size: 36,
                              )
                            : Text(
                                initial,
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ))
                        : null,
              ),
              Positioned.directional(
                textDirection: Directionality.of(context),
                end: -2,
                bottom: -2,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final photoUrl = context.watch<AuthProvider>().user?.photoUrl;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      elevation: 0,
      backgroundColor: isDark ? AppColors.darkCard : AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _avatar(photoUrl),
              const SizedBox(height: 22),
              Text(
                AppLocalizations.of(context).translate('edit_profile'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
                decoration: _fieldDecoration(
                  labelText: AppLocalizations.of(context).translate('full_name_label'),
                  icon: Icons.person_outline,
                  isDark: isDark,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
                decoration: _fieldDecoration(
                  labelText: AppLocalizations.of(context).translate('email_label'),
                  icon: Icons.email_outlined,
                  isDark: isDark,
                ),
              ),
              if (_showPassword) ...[
                const SizedBox(height: 14),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                  decoration: _fieldDecoration(
                    labelText: AppLocalizations.of(context).translate('password_label'),
                    icon: Icons.lock_outline,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context).translate('edit_profile_reauth_hint'),
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
              if (_formError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _formError!,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _isSaving ? null : _save,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: _isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  AppLocalizations.of(context).translate('btn_save'),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
                child: Text(
                  AppLocalizations.of(context).translate('btn_cancel'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
