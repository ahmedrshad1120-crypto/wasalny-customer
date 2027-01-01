import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  AuthService(this._client);

  final SupabaseClient _client;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signUp({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required String role,
    String? vehicleNumber,
  }) async {
    if (role != 'customer' && role != 'driver') {
      throw ArgumentError.value(role, 'role', 'Unsupported account role');
    }

    await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        'full_name': fullName.trim(),
        'phone': phone.trim(),
        'role': role,
        if (role == 'driver') 'vehicle_type': 'tuk_tuk',
        if (role == 'driver' && vehicleNumber != null)
          'vehicle_number': vehicleNumber.trim(),
      },
    );
  }

  Future<void> signOut() => _client.auth.signOut();
}
