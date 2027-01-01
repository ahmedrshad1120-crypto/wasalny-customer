import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../trips/trip_panel.dart';

class RoleHomePage extends StatefulWidget {
  const RoleHomePage({super.key});

  @override
  State<RoleHomePage> createState() => _RoleHomePageState();
}

class _RoleHomePageState extends State<RoleHomePage> {
  late Future<Map<String, dynamic>?> _profile;

  @override
  void initState() {
    super.initState();
    _profile = _loadProfile();
  }

  Future<Map<String, dynamic>?> _loadProfile() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return null;
    return client.from('profiles').select('full_name, role, account_status, is_active, drivers(approval_status)')
      .eq('id', user.id).maybeSingle();
  }

  Future<void> _signOut() async {
    await Supabase.instance.client.auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _profile,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('وصلني')),
            body: Center(child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('لم نتمكن من تحميل ملف الحساب. تحقق من اتصالك أو أعد تسجيل الدخول.', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(onPressed: () => setState(() => _profile = _loadProfile()), child: const Text('إعادة المحاولة')),
                TextButton(onPressed: _signOut, child: const Text('تسجيل الخروج')),
              ]),
            )),
          );
        }

        final profile = snapshot.data!;
        final role = profile['role'] as String? ?? 'customer';
        final name = profile['full_name'] as String? ?? '';
        final active = profile['is_active'] == true;
        final driverRows = profile['drivers'];
        final driverProfile = driverRows is Map<String, dynamic>
            ? driverRows
            : (driverRows is List && driverRows.isNotEmpty ? driverRows.first as Map<String, dynamic> : <String, dynamic>{});
        final approvalStatus = driverProfile['approval_status'] as String? ?? 'pending';
        final approved = approvalStatus == 'approved';

        return Scaffold(
          appBar: AppBar(
            title: const Text('وصلني'),
            actions: [IconButton(onPressed: _signOut, tooltip: 'تسجيل الخروج', icon: const Icon(Icons.logout))],
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  const Icon(Icons.electric_rickshaw, size: 64, color: Color(0xFF087F5B)),
                  const SizedBox(height: 16),
                  Text(name.isEmpty ? 'مرحبًا بك في وصلني' : 'أهلًا $name',
                    textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 24),
                  if (!active)
                    const _StatusCard(title: 'الحساب موقوف مؤقتًا', detail: 'يرجى التواصل مع الإدارة لمراجعة الحساب.', icon: Icons.pause_circle_outline)
                  else if (role == 'driver' && approvalStatus == 'rejected')
                    const _StatusCard(title: 'تم رفض طلب السائق', detail: 'يرجى التواصل مع الإدارة لمعرفة المطلوب لاستكمال المراجعة.', icon: Icons.cancel_outlined)
                  else if (role == 'driver' && !approved)
                    const _StatusCard(title: 'طلب السائق قيد المراجعة', detail: 'سيتم تفعيل استقبال الرحلات بعد موافقة الإدارة.', icon: Icons.hourglass_top)
                  else if (role == 'driver')
                    const _StatusCard(title: 'حساب السائق جاهز', detail: 'يمكنك متابعة الرحلات المتاحة والرحلات المسندة إليك.', icon: Icons.local_taxi)
                  else
                    const _StatusCard(title: 'حساب العميل جاهز', detail: 'يمكنك متابعة حالة رحلاتك وسجل الطلبات.', icon: Icons.map_outlined),
                  if (active && (role == 'customer' || (role == 'driver' && approved))) ...[
                    const SizedBox(height: 20),
                    TripPanel(role: role),
                  ],
                  const SizedBox(height: 16),
                  const Text('عمولة وصلني 10% • الحد الأدنى لرحلة التوك توك 15 جنيهًا',
                    textAlign: TextAlign.center),
                ]),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.title, required this.detail, required this.icon});
  final String title;
  final String detail;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(children: [
        Icon(icon, size: 42, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 12),
        Text(title, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(detail, textAlign: TextAlign.center),
      ]),
    ),
  );
}
