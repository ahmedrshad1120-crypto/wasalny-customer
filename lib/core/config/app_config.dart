class AppConfig {
  const AppConfig._();

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isValid {
    final uri = Uri.tryParse(supabaseUrl);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        supabaseAnonKey.trim().isNotEmpty;
  }

  static String get validationMessage {
    if (supabaseUrl.isEmpty) return 'إعداد رابط الخادم غير مكتمل.';
    final uri = Uri.tryParse(supabaseUrl);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return 'رابط الخادم غير صالح. يجب استخدام HTTPS.';
    }
    if (supabaseAnonKey.trim().isEmpty) {
      return 'مفتاح الاتصال العام غير مضبوط.';
    }
    return '';
  }
}
