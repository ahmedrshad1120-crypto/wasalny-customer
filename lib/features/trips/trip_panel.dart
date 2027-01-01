import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'trip_repository.dart';

class TripPanel extends StatefulWidget {
  const TripPanel({super.key, required this.role});
  final String role;
  @override
  State<TripPanel> createState() => _TripPanelState();
}

class _TripPanelState extends State<TripPanel> {
  late final TripRepository _repository;
  late Future<List<Map<String, dynamic>>> _trips;
  late Future<List<Map<String, dynamic>>> _available;
  late Future<List<Map<String, dynamic>>> _outside;
  late Future<List<Map<String, dynamic>>> _offers;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _repository = TripRepository(Supabase.instance.client);
    _reload();
  }

  void _reload() {
    _trips = _repository.loadTrips(role: widget.role);
    _available = widget.role == 'driver' ? _repository.loadAvailableTrips() : Future.value([]);
    _outside = widget.role == 'driver' ? _repository.loadOutsideTrips() : Future.value([]);
    _offers = widget.role == 'customer' ? _repository.loadOffersForCustomer() : Future.value([]);
  }

  Future<void> _refresh() async {
    setState(_reload);
    await Future.wait([_trips, _available, _outside, _offers]);
  }

  Future<void> _run(Future<void> Function() action, String success) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success)));
      await _refresh();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('تعذر تنفيذ العملية: $error'), backgroundColor: Colors.red.shade700,
      ));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _createOutsideTrip() async {
    final pickup = TextEditingController();
    final destination = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('طلب رحلة خارج المدينة'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: pickup, decoration: const InputDecoration(labelText: 'مكان الانطلاق')),
        TextField(controller: destination, decoration: const InputDecoration(labelText: 'الوجهة')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('إرسال الطلب')),
      ],
    ));
    if (ok == true && pickup.text.trim().isNotEmpty && destination.text.trim().isNotEmpty) {
      await _run(() async {
        await _repository.createOutsideTrip(
          pickupAddress: pickup.text.trim(), destinationAddress: destination.text.trim(),
        );
      }, 'تم إرسال طلب الرحلة. انتظر عروض السائقين.');
    }
    pickup.dispose();
    destination.dispose();
  }

  Future<void> _makeOffer(String tripId) async {
    final price = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('تقديم سعر للرحلة'),
      content: TextField(
        controller: price, keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(labelText: 'السعر بالجنيه', helperText: 'الحد الأدنى 15 جنيهًا'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('إرسال العرض')),
      ],
    ));
    final fare = double.tryParse(price.text.trim());
    if (ok == true && fare != null && fare >= 15) {
      await _run(() => _repository.submitOffer(tripId, fare), 'تم إرسال عرض السعر للعميل.');
    }
    price.dispose();
  }

  String _status(String status) => switch (status) {
    'requested' => 'بانتظار سائق/عروض',
    'accepted' => 'تم قبول الرحلة',
    'arrived' => 'السائق وصل',
    'in_progress' => 'الرحلة جارية',
    'completed' => 'مكتملة',
    'cancelled' => 'ملغاة',
    _ => status,
  };

  String? _nextStatus(String status) => switch (status) {
    'accepted' => 'arrived', 'arrived' => 'in_progress', 'in_progress' => 'completed', _ => null,
  };

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text(widget.role == 'driver' ? 'الرحلات المتاحة ورحلاتي' : 'رحلاتي',
          style: Theme.of(context).textTheme.titleLarge)),
        IconButton(onPressed: _busy ? null : _refresh, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
      ]),
      if (widget.role == 'customer')
        OutlinedButton.icon(
          onPressed: _busy ? null : _createOutsideTrip,
          icon: const Icon(Icons.route), label: const Text('طلب رحلة خارج المدينة'),
        ),
      if (widget.role == 'driver') ...[
        _sectionTitle('رحلات داخل المدينة'),
        _tripList(_available, (trip) => _TripCard(
          trip: trip, statusLabel: 'رحلة متاحة', busy: _busy, actionLabel: 'قبول الرحلة',
          onAction: () => _run(() => _repository.acceptTrip(trip['id'] as String), 'تم قبول الرحلة.'),
        )),
        _sectionTitle('طلبات خارج المدينة'),
        _tripList(_outside, (trip) => _TripCard(
          trip: trip, statusLabel: 'بانتظار عروض السائقين', busy: _busy,
          actionLabel: 'تقديم سعر', onAction: () => _makeOffer(trip['id'] as String),
        )),
      ],
      if (widget.role == 'customer') ...[
        _sectionTitle('عروض الرحلات خارج المدينة'),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _offers,
          builder: (context, snapshot) {
            if (snapshot.hasError) return Text('تعذر تحميل العروض: ${snapshot.error}');
            final offers = snapshot.data ?? [];
            if (offers.isEmpty) return const Text('لا توجد عروض أسعار جديدة.');
            return Column(children: offers.map((offer) => Card(child: ListTile(
              title: Text('عرض السائق: ${offer['proposed_fare']} جنيه'),
              subtitle: Text('رقم الرحلة: ${offer['trip_id']}'),
              trailing: Wrap(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  tooltip: 'قبول العرض', onPressed: _busy ? null : () => _run(
                    () => _repository.acceptOffer(offer['id'] as String), 'تم قبول العرض وتأكيد السائق.',
                  ), icon: const Icon(Icons.check_circle, color: Colors.green),
                ),
                IconButton(
                  tooltip: 'رفض العرض', onPressed: _busy ? null : () => _run(
                    () => _repository.rejectOffer(offer['id'] as String), 'تم رفض العرض.',
                  ), icon: const Icon(Icons.cancel_outlined),
                ),
              ]),
            ))).toList());
          },
        ),
      ],
      const SizedBox(height: 12),
      _sectionTitle(widget.role == 'driver' ? 'الرحلات المسندة إليك' : 'سجل الرحلات'),
      _tripList(_trips, (trip) {
        final status = trip['status'] as String? ?? '';
        final next = widget.role == 'driver' ? _nextStatus(status) : null;
        final canCancel = widget.role == 'customer' && status == 'requested';
        return _TripCard(
          trip: trip, statusLabel: _status(status), busy: _busy,
          actionLabel: next == 'arrived' ? 'وصلت لموقع العميل'
            : next == 'in_progress' ? 'بدء الرحلة'
            : next == 'completed' ? 'إنهاء الرحلة'
            : canCancel ? 'إلغاء الطلب' : null,
          onAction: next != null
            ? () => _run(() => _repository.updateStatus(trip['id'] as String, next), 'تم تحديث حالة الرحلة.')
            : canCancel ? () => _run(() => _repository.cancelTrip(trip['id'] as String), 'تم إلغاء الطلب.')
            : null,
        );
      }),
    ]);
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 6),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );

  Widget _tripList(
    Future<List<Map<String, dynamic>>> future,
    Widget Function(Map<String, dynamic>) buildCard,
  ) => FutureBuilder<List<Map<String, dynamic>>>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Padding(padding: EdgeInsets.all(10), child: LinearProgressIndicator());
      }
      if (snapshot.hasError) return Text('تعذر تحميل البيانات: ${snapshot.error}');
      final rows = snapshot.data ?? [];
      if (rows.isEmpty) return const Text('لا توجد طلبات حاليًا.');
      return Column(children: rows.map(buildCard).toList());
    },
  );
}

class _TripCard extends StatelessWidget {
  const _TripCard({
    required this.trip, required this.statusLabel, required this.busy,
    this.actionLabel, this.onAction,
  });
  final Map<String, dynamic> trip;
  final String statusLabel;
  final String? actionLabel;
  final bool busy;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final fare = trip['fare'];
    final distance = trip['distance_km'];
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(statusLabel, style: TextStyle(
            color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold,
          )),
          const SizedBox(height: 8),
          Text('من: ${trip['pickup_address'] ?? '—'}'),
          Text('إلى: ${trip['destination_address'] ?? '—'}'),
          const SizedBox(height: 6),
          Text('المسافة: ${distance ?? '—'} كم    •    السعر: ${fare ?? 'بانتظار عرض'} جنيه'),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 10),
            OutlinedButton(onPressed: busy ? null : onAction, child: Text(actionLabel!)),
          ],
        ]),
      ),
    );
  }
}
