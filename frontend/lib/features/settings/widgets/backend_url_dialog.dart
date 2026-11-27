import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/backend_config.dart';

/// Dialog to set the backend (laptop) URL used for Scan.
/// Saved in SharedPreferences; empty = cloud default (Render).
/// A URL is only saved after it passes format validation and a live
/// /health check, so a stale laptop IP can never silently hijack
/// Scan/Chat traffic.
class BackendUrlDialog extends StatefulWidget {
  const BackendUrlDialog({super.key});

  static Future<void> show(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (_) => const BackendUrlDialog(),
    );
  }

  @override
  State<BackendUrlDialog> createState() => _BackendUrlDialogState();
}

class _BackendUrlDialogState extends State<BackendUrlDialog> {
  late final TextEditingController _controller;
  String? _error;
  bool _isChecking = false;
  bool _healthCheckFailed = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: BackendConfig.customBaseUrl ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save({required bool force}) async {
    final url = BackendConfig.normalize(_controller.text);
    if (url.isEmpty) {
      await BackendConfig.clear();
      if (mounted) Navigator.of(context).pop();
      return;
    }
    if (!BackendConfig.isValidUrl(url)) {
      setState(() {
        _error = 'Please enter a valid backend URL, e.g. http://192.168.1.5:8000';
        _healthCheckFailed = false;
      });
      return;
    }
    if (!force) {
      setState(() {
        _error = null;
        _healthCheckFailed = false;
        _isChecking = true;
      });
      final reachable = await BackendConfig.healthCheck(url);
      if (!mounted) return;
      setState(() => _isChecking = false);
      if (!reachable) {
        setState(() {
          _error =
              'Could not reach a backend at this URL. Check the address and make sure the server is running.';
          _healthCheckFailed = true;
        });
        return;
      }
    }
    await BackendConfig.save(url);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final customUrlSet = BackendConfig.isCustomUrlSet;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Backend URL',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Leave empty to use the cloud backend. Only enter a laptop URL when testing a local backend on the same Wi-Fi.',
              style: TextStyle(fontSize: 13, height: 1.5),
            ),
            if (customUrlSet) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.warning.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.warning,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Custom backend is set: ${BackendConfig.customBaseUrl}. Scans and chat use this URL instead of the cloud backend. If you change Wi-Fi, this can stop working — tap Default to go back to the cloud backend.',
                        style: const TextStyle(fontSize: 12, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Backend URL',
                hintText: 'http://192.168.1.5:8000',
                prefixIcon: Icon(Icons.dns_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.error,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Abhi: ${ApiConstants.baseUrl}',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            if (_isChecking) ...[
              const SizedBox(height: 12),
              const Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Checking backend…',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isChecking
              ? null
              : () async {
                  await BackendConfig.clear();
                  if (context.mounted) Navigator.of(context).pop();
                },
          child: const Text(
            'Default',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        if (_healthCheckFailed)
          TextButton(
            onPressed: _isChecking ? null : () => _save(force: true),
            child: const Text('Save anyway'),
          ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _isChecking ? null : () => _save(force: false),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
