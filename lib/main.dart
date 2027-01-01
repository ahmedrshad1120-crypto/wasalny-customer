
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Optional alternate Supabase-compatible HTTPS endpoint. Configure only after
// deploying and verifying a trusted proxy or Supabase custom domain.
const supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://jtinryxmrknwryvooyyz.supabase.co',
);

// يمرر مفتاح Supabase العام وقت تشغيل التطبيق.
const supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (supabaseKey.isEmpty) {
    runApp(const ConfigErrorApp());
    return;
  }

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseKey,
  );

  runApp(const WasalnyApp());
}

final supabase = Supabase.instance.client;

const green = Color(0xFF087F5B);

class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'يلزم تمرير مفتاح Supabase العام عند تشغيل التطبيق.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class WasalnyApp extends StatelessWidget {
  const WasalnyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'وصلني',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        fontFamily: 'Arial',
      ),
      home: const StartPage(),
    );
  }
}

class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  bool checking = true;

  @override
  void initState() {
    super.initState();
    checkSession();
  }

  Future<void> checkSession() async {
    final user = supabase.auth.currentUser;

    if (user != null) {
      try {
        final profile = await supabase
            .from('profiles')
            .select('role,is_active')
            .eq('id', user.id)
            .single();

        if (!mounted) return;

        if (profile['is_active'] == true) {
          openHome(profile['role'] as String);
          return;
        }
      } catch (_) {}
    }

    if (mounted) {
      setState(() => checking = false);
    }
  }

  void openHome(String role) {
    final page = role == 'driver'
        ? const DriverPage()
        : const CustomerPage();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return const AuthPage();
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final vehicleType = TextEditingController();
  final vehicleNumber = TextEditingController();

  String role = 'customer';
  bool registering = false;
  bool loading = false;
  bool obscure = true;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    password.dispose();
    vehicleType.dispose();
    vehicleNumber.dispose();
    super.dispose();
  }

  void message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  // DNS lookup failures happen before the request reaches Supabase.
  // Retry only this specific failure; do not retry arbitrary auth errors.
  Future<T> _withDnsRetry<T>(Future<T> Function() request) async {
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        return await request();
      } catch (error) {
        final details = error.toString().toLowerCase();
        final isDnsError = details.contains('failed host lookup') ||
            details.contains('no address associated with hostname') ||
            details.contains('errno = 7');

        if (!isDnsError || attempt == 2) rethrow;
        await Future.delayed(Duration(seconds: attempt + 1));
      }
    }

    throw StateError('DNS retry attempts exhausted.');
  }

  Future<void> submit() async {
    if (email.text.trim().isEmpty ||
        password.text.length < 6) {
      message('أدخل البريد الإلكتروني وكلمة مرور لا تقل عن 6 أحرف.');
      return;
    }

    if (registering &&
        (name.text.trim().isEmpty || phone.text.trim().isEmpty)) {
      message('أدخل الاسم ورقم الهاتف.');
      return;
    }

    if (registering &&
        role == 'driver' &&
        (vehicleType.text.trim().isEmpty ||
            vehicleNumber.text.trim().isEmpty)) {
      message('أدخل نوع المركبة ورقمها.');
      return;
    }

    setState(() => loading = true);

    try {
      if (registering) {
        final response = await _withDnsRetry(() => supabase.auth.signUp(
          email: email.text.trim(),
          password: password.text,
          data: {
            'full_name': name.text.trim(),
            'phone': phone.text.trim(),
            'role': role,
            if (role == 'driver') ...{
              'vehicle_type': vehicleType.text.trim(),
              'vehicle_number': vehicleNumber.text.trim(),
            },
          },
        ));

        if (!mounted) return;

        if (response.session == null) {
          message('تم إنشاء الحساب. راجع بريدك الإلكتروني لتأكيد التسجيل.');
          setState(() {
            registering = false;
            loading = false;
          });
          return;
        }

        await enterAccount(response.user!.id);
      } else {
        await _withDnsRetry(() => supabase.auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text,
        ));

        final user = supabase.auth.currentUser;
        if (user == null) throw Exception('تعذر تحديد الحساب.');

        await enterAccount(user.id);
      }
    } on AuthException catch (e) {
      message(e.message);
    } catch (e) {
      final errorText = e.toString().toLowerCase();
      final isDnsError = errorText.contains('failed host lookup') ||
          errorText.contains('no address associated with hostname') ||
          errorText.contains('errno = 7');

      if (isDnsError) {
        message(
          'تعذر الوصول إلى خادم وصلني عبر شبكة الإنترنت الحالية. '
          'أعد المحاولة بعد لحظات أو بدّل بين Wi-Fi وبيانات الهاتف. '
          'لم يتم إرسال طلب التسجيل إلى الخادم.',
        );
      } else {
        message('تعذر إتمام العملية: $e');
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> enterAccount(String userId) async {
    final profile = await supabase
        .from('profiles')
        .select('role,is_active')
        .eq('id', userId)
        .single();

    if (profile['is_active'] != true) {
      await supabase.auth.signOut();
      throw Exception('الحساب غير نشط. يرجى التواصل مع الإدارة.');
    }

    final accountRole = profile['role'] as String;

    if (!mounted) return;

    final page = accountRole == 'driver'
        ? const DriverPage()
        : const CustomerPage();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  Widget field(
    TextEditingController controller,
    String label, {
    TextInputType keyboard = TextInputType.text,
    bool secret = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        obscureText: secret && obscure,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
          suffixIcon: secret
              ? IconButton(
                  icon: Icon(
                    obscure ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () => setState(() => obscure = !obscure),
                )
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        backgroundColor: green,
        foregroundColor: Colors.white,
        title: const Text('وصلني'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.electric_rickshaw, size: 75, color: green),
                const SizedBox(height: 12),
                Text(
                  registering ? 'إنشاء حساب جديد' : 'تسجيل الدخول',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),

                if (registering) ...[
                  const Text(
                    'نوع الحساب',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'customer',
                        label: Text('عميل'),
                        icon: Icon(Icons.person),
                      ),
                      ButtonSegment(
                        value: 'driver',
                        label: Text('سائق'),
                        icon: Icon(Icons.electric_rickshaw),
                      ),
                    ],
                    selected: {role},
                    onSelectionChanged: (value) {
                      setState(() => role = value.first);
                    },
                  ),
                  const SizedBox(height: 18),
                  field(name, 'الاسم بالكامل'),
                  field(
                    phone,
                    'رقم الهاتف',
                    keyboard: TextInputType.phone,
                  ),
                ],

                field(
                  email,
                  'البريد الإلكتروني',
                  keyboard: TextInputType.emailAddress,
                ),
                field(password, 'كلمة المرور', secret: true),

                if (registering && role == 'driver') ...[
                  const SizedBox(height: 8),
                  const Text(
                    'بيانات المركبة',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  field(vehicleType, 'نوع المركبة'),
                  field(vehicleNumber, 'رقم المركبة'),
                ],

                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: green,
                    padding: const EdgeInsets.all(16),
                  ),
                  onPressed: loading ? null : submit,
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          registering ? 'إنشاء الحساب' : 'دخول',
                          style: const TextStyle(fontSize: 17),
                        ),
                ),
                TextButton(
                  onPressed: loading
                      ? null
                      : () => setState(() => registering = !registering),
                  child: Text(
                    registering
                        ? 'لديك حساب؟ تسجيل الدخول'
                        : 'ليس لديك حساب؟ أنشئ حسابًا جديدًا',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DriverPage extends StatelessWidget {
  const DriverPage({super.key});

  Future<void> signOut(BuildContext context) async {
    await supabase.auth.signOut();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('وصلني - السائق'),
        backgroundColor: green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => signOut(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: FutureBuilder(
        future: supabase
            .from('drivers')
            .select('approval_status')
            .eq('id', supabase.auth.currentUser!.id)
            .maybeSingle(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('تعذر تحميل بيانات السائق.'));
          }

          final status = snapshot.data?['approval_status'];

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.electric_rickshaw, size: 85, color: green),
                  const SizedBox(height: 20),
                  const Text(
                    'أهلاً بك في وصلني',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),
                  if (status == 'approved')
                    const Text(
                      'تم قبول حسابك. سيتم تفعيل استقبال الرحلات في المرحلة التالية.',
                      textAlign: TextAlign.center,
                    )
                  else if (status == 'rejected')
                    const Text(
                      'تم رفض طلب التسجيل. يرجى التواصل مع الإدارة.',
                      textAlign: TextAlign.center,
                    )
                  else
                    const Text(
                      'حسابك قيد مراجعة الإدارة. سنخبرك عند الموافقة.',
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class CustomerPage extends StatelessWidget {
  const CustomerPage({super.key});

  Future<void> signOut(BuildContext context) async {
    await supabase.auth.signOut();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        backgroundColor: green,
        foregroundColor: Colors.white,
        title: const Text('وصلني'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => signOut(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 30),
            const Icon(Icons.electric_rickshaw, size: 100, color: green),
            const SizedBox(height: 15),
            const Text(
              'أهلاً بيك في وصلني',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'مشوارك معانا أسهل وأسرع',
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            const Text(
              'تم تسجيل دخولك بنجاح. سنكمل ربط طلب الرحلات في المرحلة التالية.',
              textAlign: TextAlign.center,
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
