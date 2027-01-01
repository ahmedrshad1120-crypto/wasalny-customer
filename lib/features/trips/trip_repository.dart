import 'package:supabase_flutter/supabase_flutter.dart';

class TripRepository {
  TripRepository(this._client);
  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> loadTrips({required String role}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw StateError('Authentication required');
    final query = _client.from('trips').select(
      'id, customer_id, driver_id, pickup_address, destination_address, distance_km, fare, commission, status, trip_type, offers_open, created_at',
    );
    final rows = role == 'driver'
        ? await query.eq('driver_id', userId).order('created_at', ascending: false).limit(30)
        : await query.eq('customer_id', userId).order('created_at', ascending: false).limit(30);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> loadAvailableTrips() async {
    final rows = await _client.from('trips').select(
      'id, pickup_address, destination_address, distance_km, fare, status, trip_type, created_at',
    ).isFilter('driver_id', null).eq('status', 'requested').eq('trip_type', 'city')
      .order('created_at', ascending: false).limit(30);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> loadOutsideTrips() async {
    final rows = await _client.from('trips').select(
      'id, pickup_address, destination_address, status, trip_type, created_at',
    ).isFilter('driver_id', null).eq('status', 'requested')
      .eq('trip_type', 'outside').eq('offers_open', true)
      .order('created_at', ascending: false).limit(30);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> loadOffersForCustomer() async {
    final rows = await _client.from('trip_offers').select(
      'id, trip_id, driver_id, proposed_fare, status, created_at',
    ).eq('status', 'pending').order('created_at', ascending: false).limit(100);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<String> createCityTrip({
    required String pickupAddress,
    required String destinationAddress,
    required double distanceKm,
  }) async {
    final result = await _client.rpc('create_wasalny_trip', params: {
      'p_pickup_address': pickupAddress,
      'p_destination_address': destinationAddress,
      'p_distance_km': distanceKm,
    });
    return result as String;
  }

  Future<String> createOutsideTrip({
    required String pickupAddress,
    required String destinationAddress,
  }) async {
    final result = await _client.rpc('create_wasalny_outside_trip', params: {
      'p_pickup_address': pickupAddress,
      'p_destination_address': destinationAddress,
    });
    return result as String;
  }

  Future<void> submitOffer(String tripId, double fare) async {
    await _client.rpc('submit_wasalny_trip_offer', params: {
      'p_trip_id': tripId,
      'p_proposed_fare': fare,
    });
  }

  Future<void> acceptOffer(String offerId) async {
    await _client.rpc('accept_wasalny_trip_offer', params: {'p_offer_id': offerId});
  }

  Future<void> rejectOffer(String offerId) async {
    await _client.rpc('reject_wasalny_trip_offer', params: {'p_offer_id': offerId});
  }

  Future<void> acceptTrip(String tripId) async {
    await _client.rpc('accept_wasalny_trip', params: {'p_trip_id': tripId});
  }

  Future<void> updateStatus(String tripId, String status) async {
    await _client.rpc('update_wasalny_trip_status', params: {
      'p_trip_id': tripId, 'p_new_status': status,
    });
  }

  Future<void> cancelTrip(String tripId) async {
    await _client.rpc('cancel_wasalny_trip', params: {'p_trip_id': tripId});
  }
}
