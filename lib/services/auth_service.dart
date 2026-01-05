import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Sign out the current user
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}