import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://jtinryxmrknwryvooyyz.supabase.co';
const supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY');
final supabase = Supabase.instance.client;
const green = Color(0xFF087F5B);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (supabaseKey.isEmpty) {
    runApp(const ConfigErrorApp());
    return;
  }
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
  runApp(const WasalnyApp());
}

class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({super.key});
  @override
  Widget build(BuildContext context) => const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'يلزم إعداد مفتاح Supabase العام قبل تشغيل التطبيق.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
}

class WasalnyApp extends StatelessWidget {
  const WasalnyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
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
    _checkSession();
  }

  Future<void> _checkSession() async {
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
          _openHome(profile['role'] as String);
          return;
        }
      } catch (_) {
        // Keep the user on the sign-in page if the profile is unavailable.
      }
    }
    if (mounted) setState(() => checking = false);
  }

  void _openHome(String role) {
    final page = role == 'driver' ? const DriverPage() : const CustomerPage();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) => checking
      ? const Scaffold(body: Center(child: CircularProgressIndicator()))
      : const AuthPage();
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

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> _submit() async {
    if (email.text.trim().isEmpty || password.text.length < 6) {
      _message('أدخل البريد الإلكتروني وكلمة مرور لا تقل عن 6 أحرف.');
      return;
    }
    if (registering && (name.text.trim().isEmpty || phone.text.trim().isEmpty)) {
      _message('أدخل الاسم ورقم الهاتف.');
      return;
    }
    if (registering &&
        role == 'driver' &&
        (vehicleType.text.trim().isEmpty || vehicleNumber.text.trim().isEmpty)) {
      _message('أدخل نوع المركبة ورقمها.');
      return;
    }

    setState(() => loading = true);
    try {
      if (registering) {
        final response = await supabase.auth.signUp(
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
        );
        if (!mounted) return;
        if (response.session == null) {
          _message('تم إنشاء الحساب. راجع بريدك الإلكتروني لتأكيد التسجيل.');
          setState(() => registering = false);
          return;
        }
        await _enterAccount(response.user!.id);
      } else {
        await supabase.auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text,
        );
        final user = supabase.auth.currentUser;
        if (user == null) throw Exception('تعذر تحديد الحساب.');
        await _enterAccount(user.id);
      }
    } on AuthException catch (e) {
      _message(e.message);
    } catch (e) {
      _message('تعذر إتمام العملية: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _enterAccount(String userId) async {
    final profile = await supabase
        .from('profiles')
        .select('role,is_active')
        .eq('id', userId)
        .single();
    if (profile['is_active'] != true) {
      await supabase.auth.signOut();
      throw Exception('الحساب غير نشط. يرجى التواصل مع الإدارة.');
    }
    if (!mounted) return;
    final page = profile['role'] == 'driver'
        ? const DriverPage()
        : const CustomerPage();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page));
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType keyboard = TextInputType.text,
    bool secret = false,
  }) =>
      Padding(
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
                    icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => obscure = !obscure),
                  )
                : null,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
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
                    style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  if (registering) ...[
                    const Text('نوع الحساب', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'customer', label: Text('عميل'), icon: Icon(Icons.person)),
                        ButtonSegment(value: 'driver', label: Text('سائق'), icon: Icon(Icons.electric_rickshaw)),
                      ],
                      selected: {role},
                      onSelectionChanged: (value) => setState(() => role = value.first),
                    ),
                    const SizedBox(height: 18),
                    _field(name, 'الاسم بالكامل'),
                    _field(phone, 'رقم الهاتف', keyboard: TextInputType.phone),
                  ],
                  _field(email, 'البريد الإلكتروني', keyboard: TextInputType.emailAddress),
                  _field(password, 'كلمة المرور', secret: true),
                  if (registering && role == 'driver') ...[
                    const SizedBox(height: 8),
                    const Text('بيانات المركبة', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _field(vehicleType, 'نوع المركبة'),
                    _field(vehicleNumber, 'رقم المركبة'),
                  ],
                  const SizedBox(height: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: green, padding: const EdgeInsets.all(16)),
                    onPressed: loading ? null : _submit,
                    child: loading
                        ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text(registering ? 'إنشاء الحساب' : 'دخول', style: const TextStyle(fontSize: 17)),
                  ),
                  TextButton(
                    onPressed: loading ? null : () => setState(() => registering = !registering),
                    child: Text(registering ? 'لديك حساب؟ تسجيل الدخول' : 'ليس لديك حساب؟ أنشئ حسابًا جديدًا'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

Future<void> signOutToAuth(BuildContext context) async {
  await supabase.auth.signOut();
  if (!context.mounted) return;
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const AuthPage()),
    (_) => false,
  );
}

String tripStatusLabel(String status) {
  switch (status) {
    case 'requested': return 'بانتظار سائق';
    case 'accepted': return 'تم قبول الرحلة';
    case 'arrived': return 'السائق وصل';
    case 'in_progress': return 'الرحلة جارية';
    case 'completed': return 'مكتملة';
    case 'cancelled': return 'ملغاة';
    default: return status;
  }
}

class CustomerPage extends StatefulWidget {
  const CustomerPage({super.key});
  @override
  State<CustomerPage> createState() => _CustomerPageState();
}

class _CustomerPageState extends State<CustomerPage> {
  final pickup = TextEditingController();
  final destination = TextEditingController();
  final distance = TextEditingController();
  bool sending = false;

  @override
  void dispose() {
    pickup.dispose();
    destination.dispose();
    distance.dispose();
    super.dispose();
  }

  void message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> requestTrip() async {
    final km = double.tryParse(distance.text.trim().replaceAll(',', '.'));
    if (pickup.text.trim().isEmpty || destination.text.trim().isEmpty || km == null || km <= 0) {
      message('أدخل مكان الانطلاق والوجهة والمسافة بالكيلومتر بشكل صحيح.');
      return;
    }
    setState(() => sending = true);
    try {
      await supabase.rpc('create_wasalny_trip', params: {
        'p_pickup_address': pickup.text.trim(),
        'p_destination_address': destination.text.trim(),
        'p_distance_km': km,
      });
      pickup.clear();
      destination.clear();
      distance.clear();
      message('تم إرسال طلب الرحلة. جاري البحث عن سائق.');
    } catch (e) {
      message('تعذر إنشاء الرحلة: $e');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> cancelTrip(String tripId) async {
    try {
      await supabase.rpc('cancel_wasalny_trip', params: {'p_trip_id': tripId});
      message('تم إلغاء طلب الرحلة.');
    } catch (e) {
      message('تعذر إلغاء الرحلة: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = supabase.auth.currentUser!.id;
    final trips = supabase.from('trips').stream(primaryKey: ['id']).eq('customer_id', userId).order('created_at', ascending: false);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        backgroundColor: green,
        foregroundColor: Colors.white,
        title: const Text('وصلني - العميل'),
        actions: [IconButton(onPressed: () => signOutToAuth(context), icon: const Icon(Icons.logout))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(Icons.electric_rickshaw, size: 68, color: green),
          const Text('اطلب مشوارك بسهولة', textAlign: TextAlign.center, style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('طلب رحلة جديدة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  TextField(controller: pickup, decoration: const InputDecoration(labelText: 'مكان الانطلاق', border: OutlineInputBorder(), prefixIcon: Icon(Icons.my_location))),
                  const SizedBox(height: 10),
                  TextField(controller: destination, decoration: const InputDecoration(labelText: 'الوجهة', border: OutlineInputBorder(), prefixIcon: Icon(Icons.location_on))),
                  const SizedBox(height: 10),
                  TextField(controller: distance, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'المسافة التقريبية بالكيلومتر', border: OutlineInputBorder(), suffixText: 'كم')),
                  const SizedBox(height: 8),
                  const Text('السعر يُحسب تلقائيًا وفق تعريفة الإدارة والحد الأدنى المعتمد. أدخل المسافة التقريبية حاليًا.', style: TextStyle(color: Colors.black54, fontSize: 12)),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: sending ? null : requestTrip,
                    style: FilledButton.styleFrom(backgroundColor: green, padding: const EdgeInsets.all(15)),
                    child: sending ? const CircularProgressIndicator(color: Colors.white) : const Text('اطلب الرحلة'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text('رحلاتي', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: trips,
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Padding(padding: EdgeInsets.all(16), child: Text('تعذر تحميل الرحلات. تحقق من صلاحيات قاعدة البيانات.'));
              if (!snapshot.hasData) return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
              final rows = snapshot.data!;
              if (rows.isEmpty) return const Padding(padding: EdgeInsets.all(18), child: Text('لا توجد رحلات حتى الآن.', textAlign: TextAlign.center));
              return Column(
                children: rows.map((trip) {
                  final status = trip['status']?.toString() ?? '';
                  return Card(
                    child: ListTile(
                      title: Text('${trip['pickup_address']} ← ${trip['destination_address']}'),
                      subtitle: Text('${tripStatusLabel(status)} • ${trip['fare']} جنيه'),
                      isThreeLine: true,
                      trailing: status == 'requested'
                          ? IconButton(icon: const Icon(Icons.cancel_outlined, color: Colors.red), tooltip: 'إلغاء الطلب', onPressed: () => cancelTrip(trip['id'].toString()))
                          : const Icon(Icons.route, color: green),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class DriverPage extends StatefulWidget {
  const DriverPage({super.key});
  @override
  State<DriverPage> createState() => _DriverPageState();
}

class _DriverPageState extends State<DriverPage> {
  Future<void> action(String rpc, Map<String, dynamic> params, String success) async {
    try {
      await supabase.rpc(rpc, params: params);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر تنفيذ العملية: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final driverId = supabase.auth.currentUser!.id;
    return Scaffold(
      appBar: AppBar(
        title: const Text('وصلني - السائق'),
        backgroundColor: green,
        foregroundColor: Colors.white,
        actions: [IconButton(onPressed: () => signOutToAuth(context), icon: const Icon(Icons.logout))],
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: supabase.from('drivers').select('approval_status').eq('id', driverId).maybeSingle(),
        builder: (context, approval) {
          if (approval.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (approval.hasError) return const Center(child: Text('تعذر تحميل حالة اعتماد السائق.'));
          final status = approval.data?['approval_status']?.toString();
          if (status != 'approved') {
            final text = status == 'rejected' ? 'تم رفض طلب التسجيل. يرجى التواصل مع الإدارة.' : 'حسابك قيد مراجعة الإدارة. ستظهر الرحلات بعد اعتماد حسابك.';
            return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.verified_user_outlined, size: 72, color: green), const SizedBox(height: 18), Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18))])));
          }
          final trips = supabase.from('trips').stream(primaryKey: ['id']).order('created_at', ascending: false);
          return StreamBuilder<List<Map<String, dynamic>>>(
            stream: trips,
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Center(child: Text('تعذر تحميل الرحلات المتاحة.'));
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final rows = snapshot.data!.where((t) => (t['driver_id'] == null && t['status'] == 'requested') || t['driver_id'] == driverId).toList();
              if (rows.isEmpty) return const Center(child: Text('لا توجد رحلات متاحة حاليًا.'));
              return ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  const Text('الرحلات المتاحة ورحلاتي', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  ...rows.map((trip) {
                    final tripId = trip['id'].toString();
                    final tripStatus = trip['status'].toString();
                    final assigned = trip['driver_id'] == driverId;
                    Widget? button;
                    if (!assigned && tripStatus == 'requested') {
                      button = FilledButton(onPressed: () => action('accept_wasalny_trip', {'p_trip_id': tripId}, 'تم قبول الرحلة.'), child: const Text('قبول الرحلة'));
                    } else if (assigned && tripStatus == 'accepted') {
                      button = FilledButton(onPressed: () => action('update_wasalny_trip_status', {'p_trip_id': tripId, 'p_new_status': 'arrived'}, 'تم تحديث الحالة: وصلت إلى العميل.'), child: const Text('وصلت إلى العميل'));
                    } else if (assigned && tripStatus == 'arrived') {
                      button = FilledButton(onPressed: () => action('update_wasalny_trip_status', {'p_trip_id': tripId, 'p_new_status': 'in_progress'}, 'بدأت الرحلة.'), child: const Text('بدء الرحلة'));
                    } else if (assigned && tripStatus == 'in_progress') {
                      button = FilledButton(onPressed: () => action('update_wasalny_trip_status', {'p_trip_id': tripId, 'p_new_status': 'completed'}, 'تم إنهاء الرحلة.'), child: const Text('إنهاء الرحلة'));
                    }
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('${trip['pickup_address']} ← ${trip['destination_address']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 6),
                            Text('المسافة: ${trip['distance_km']} كم • الأجرة: ${trip['fare']} جنيه'),
                            Text('الحالة: ${tripStatusLabel(tripStatus)}'),
                            if (button != null) ...[const SizedBox(height: 10), button],
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
