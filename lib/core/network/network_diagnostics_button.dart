import 'dart:io';

import 'package:flutter/material.dart';

import '../config/app_config.dart';

class NetworkDiagnosticsButton extends StatefulWidget {
  const NetworkDiagnosticsButton({super.key});

  @override
  State<NetworkDiagnosticsButton> createState() => _NetworkDiagnosticsButtonState();
}

class _NetworkDiagnosticsButtonState extends State<NetworkDiagnosticsButton> {
  bool _checking = false;

  Future<void> _check() async {
    setState(() => _checking = true);
    String? failure;
    final httpClient = HttpClient()
      ..connectionTimeout = const Duration(seconds: 8);
    try {
      final endpoint = Uri.parse('${AppConfig.supabaseUrl}/auth/v1/settings');
      final request = await httpClient.getUrl(endpoint).timeout(const Duration(seconds: 10));
      request.headers.set('apikey', AppConfig.supabaseAnonKey);
      final response = await request.close().timeout(const Duration(seconds: 10));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        failure = 'الخادم استجاب برمز HTTP ${response.statusCode}.';
      } else {
        await response.drain<void>();
      }
    } catch (error) {
      failure = error.toString();
    } finally {
      httpClient.close(force: true);
      if (mounted) setState(() => _checking = false);
    }

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(failure == null ? 'الاتصال يعمل' : 'تعذر الاتصال بالخادم'),
        content: Text(
          failure == null
              ? 'تم الوصول إلى خادم وصلني عبر اتصال الإنترنت الحالي.'
              : 'لم نتمكن من الوصول إلى خادم وصلني. جرّب شبكة أخرى إذا استمرت المشكلة.\n\nالتفاصيل: $failure',
          textDirection: TextDirection.rtl,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('إغلاق')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => TextButton.icon(
        onPressed: _checking ? null : _check,
        icon: _checking
            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.network_check),
        label: Text(_checking ? 'جارٍ اختبار الاتصال...' : 'اختبار الاتصال بالخادم'),
      );
}
