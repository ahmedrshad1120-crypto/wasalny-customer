import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
    try {
      final row = await Supabase.instance.client
          .from('app_settings')
          .select('id')
          .eq('id', 1)
          .maybeSingle()
          .timeout(const Duration(seconds: 12));
      if (row == null) failure = 'اتصلنا بالخادم لكن إعدادات التطبيق غير متاحة.';
    } catch (error) {
      failure = error.toString();
    } finally {
      if (mounted) setState(() => _checking = false);
    }

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(failure == null ? 'الاتصال يعمل' : 'تعذر الاتصال بالخادم'),
        content: Text(
          failure == null
              ? 'تم الوصول إلى خادم وصلني بنجاح عبر اتصال الإنترنت الحالي.'
              : 'لم نتمكن من الوصول إلى خادم وصلني. تحقق من الشبكة ثم أعد الاختبار.\n\nالتفاصيل: $failure',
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
