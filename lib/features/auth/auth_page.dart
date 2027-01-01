import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_service.dart';
import '../../core/network/network_diagnostics_button.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _vehicleNumber = TextEditingController();
  bool _isRegister = false;
  bool _busy = false;
  bool _obscure = true;
  String _role = 'customer';

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _vehicleNumber.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final service = AuthService(Supabase.instance.client);
      if (_isRegister) {
        await service.signUp(
          fullName: _name.text,
          phone: _phone.text,
          email: _email.text,
          password: _password.text,
          role: _role,
          vehicleNumber: _vehicleNumber.text,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إنشاء الحساب. إذا طُلب تأكيد البريد، افتح رسالة التأكيد ثم سجّل الدخول.'),
          ),
        );
        setState(() => _isRegister = false);
      } else {
        await service.signIn(email: _email.text, password: _password.text);
      }
    } on AuthException catch (error) {
      _showError(error.message);
    } catch (error) {
      _showError('تعذر إكمال العملية. تحقق من البيانات والاتصال ثم حاول مجددًا.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red.shade700),
    );
  }

  String? _required(String? value, String label) =>
      value == null || value.trim().isEmpty ? 'أدخل $label' : null;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.electric_rickshaw, size: 72, color: colors.primary),
                    const SizedBox(height: 12),
                    Text('وصلني', textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(_isRegister ? 'إنشاء حساب جديد' : 'سجّل الدخول للمتابعة',
                      textAlign: TextAlign.center),
                    const SizedBox(height: 28),
                    if (_isRegister) ...[
                      TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'الاسم بالكامل', prefixIcon: Icon(Icons.person_outline)),
                        validator: (v) => _required(v, 'الاسم')),
                      const SizedBox(height: 12),
                      TextFormField(controller: _phone, keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(labelText: 'رقم الهاتف', prefixIcon: Icon(Icons.phone_outlined)),
                        validator: (v) => _required(v, 'رقم الهاتف')),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _role,
                        decoration: const InputDecoration(labelText: 'نوع الحساب', prefixIcon: Icon(Icons.badge_outlined)),
                        items: const [
                          DropdownMenuItem(value: 'customer', child: Text('عميل')),
                          DropdownMenuItem(value: 'driver', child: Text('سائق')),
                        ],
                        onChanged: _busy ? null : (value) => setState(() => _role = value ?? 'customer'),
                      ),
                      if (_role == 'driver') ...[
                        const SizedBox(height: 12),
                        TextFormField(controller: _vehicleNumber,
                          decoration: const InputDecoration(labelText: 'رقم المركبة (اختياري)', prefixIcon: Icon(Icons.directions_car_outlined))),
                      ],
                      const SizedBox(height: 12),
                    ],
                    TextFormField(controller: _email, keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'البريد الإلكتروني', prefixIcon: Icon(Icons.email_outlined)),
                      validator: (v) {
                        if (v == null || !v.contains('@') || !v.contains('.')) return 'أدخل بريدًا إلكترونيًا صحيحًا';
                        return null;
                      }),
                    const SizedBox(height: 12),
                    TextFormField(controller: _password, obscureText: _obscure,
                      decoration: InputDecoration(labelText: 'كلمة المرور', prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                          onPressed: () => setState(() => _obscure = !_obscure))),
                      validator: (v) => (v == null || v.length < 8) ? 'كلمة المرور يجب ألا تقل عن 8 أحرف' : null),
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: _busy ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(_isRegister ? 'إنشاء الحساب' : 'تسجيل الدخول'),
                      ),
                    ),
                    TextButton(
                      onPressed: _busy ? null : () => setState(() => _isRegister = !_isRegister),
                      child: Text(_isRegister ? 'لديك حساب بالفعل؟ سجّل الدخول' : 'ليس لديك حساب؟ أنشئ حسابًا'),
                    ),
                    const SizedBox(height: 12),
                    Text('بياناتك محمية، وصلاحيات العميل والسائق تُراجع من الخادم.',
                      textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                    const NetworkDiagnosticsButton(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
