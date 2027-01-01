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
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _repository = TripRepository(Supabase.instance.client);
    _reload();
  }

  void _reload() {
    _trips = _repository.loadTrips(role: widget.role);
    _available = widget.role == 'driver'
        ? _repository.loadAvailableTrips()
        : Future.value(<Map<String, dynamic>>[]);
  }

  Future<void> _refresh() async {
    setState(_reload);
    await Future.wait([_trips, _available]);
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تنفيذ العملية: $error'), backgroundColor: Colors.red.shade700),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _status(String status) => switch (status) {
    'requested' => 'بانتظار سائق',
    'accepted' => 'تم قبول الرحلة',
    'arrived' => 'السائق وصل',
    'in_progress' => 'الرحلة جارية',
    'completed' => 'مكتملة',
    'cancelled' => 'ملغاة',
    _ => status,
  };

  String? _nextStatus(String status) => switch (status) {
    'accepted' => 'arrived',
    'arrived' => 'in_progress',
    'in_progress' => 'completed',
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          Expanded(child: Text(widget.role == 'driver' ? 'الرحلات المتاحة ورحلاتي' : 'رحلاتي',
            style: Theme.of(context).textTheme.titleLarge)),
          IconButton(onPressed: _busy ? null : _refresh, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
        ]),
        if (widget.role == 'driver')
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _available,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(padding: EdgeInsets.all(12), child: LinearProgressIndicator());
              }
              if (snapshot.hasError) return Text('تعذر تحميل الرحلات المتاحة: ${snapshot.error}');
              final rows = snapshot.data ?? [];
              if (rows.isEmpty) return const Text('لا توجد رحلات جديدة متاحة حاليًا.');
              return Column(children: rows.map((trip) => _TripCard(
                trip: trip,
                statusLabel: 'رحلة متاحة',
                actionLabel: 'قبول الرحلة',
                busy: _busy,
                onAction: () => _run(() => _repository.acceptTrip(trip['id'] as String), 'تم قبول الرحلة.'),
              )).toList());
            },
          ),
        const SizedBox(height: 12),
        Text(widget.role == 'driver' ? 'الرحلات المسندة إليك' : 'سجل الرحلات',
          style: Theme.of(context).textTheme.titleMedium),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _trips,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(padding: EdgeInsets.all(12), child: LinearProgressIndicator());
            }
            if (snapshot.hasError) return Text('تعذر تحميل الرحلات: ${snapshot.error}');
            final rows = snapshot.data ?? [];
            if (rows.isEmpty) return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('لا توجد رحلات حتى الآن.'),
            );
            return Column(children: rows.map((trip) {
              final status = trip['status'] as String? ?? '';
              final next = widget.role == 'driver' ? _nextStatus(status) : null;
              final canCancel = widget.role == 'customer' && status == 'requested';
              return _TripCard(
                trip: trip,
                statusLabel: _status(status),
                actionLabel: next == 'arrived' ? 'وصلت لموقع العميل'
                    : next == 'in_progress' ? 'بدء الرحلة'
                    : next == 'completed' ? 'إنهاء الرحلة'
                    : canCancel ? 'إلغاء الطلب' : null,
                busy: _busy,
                onAction: next != null
                    ? () => _run(() => _repository.updateStatus(trip['id'] as String, next), 'تم تحديث حالة الرحلة.')
                    : canCancel
                        ? () => _run(() => _repository.cancelTrip(trip['id'] as String), 'تم إلغاء الطلب.')
                        : null,
              );
            }).toList());
          },
        ),
      ],
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({
    required this.trip,
    required this.statusLabel,
    required this.busy,
    this.actionLabel,
    this.onAction,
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
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          )),
          const SizedBox(height: 8),
          Text('من: ${trip['pickup_address'] ?? '—'}'),
          Text('إلى: ${trip['destination_address'] ?? '—'}'),
          const SizedBox(height: 6),
          Text('المسافة: ${distance ?? '—'} كم    •    السعر: ${fare ?? 'يحدد لاحقًا'} جنيه'),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 10),
            OutlinedButton(onPressed: busy ? null : onAction, child: Text(actionLabel!)),
          ],
        ]),
      ),
    );
  }
}
