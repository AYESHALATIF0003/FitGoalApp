import 'package:supabase_flutter/supabase_flutter.dart';

class DatabaseService {
  final _supabase = Supabase.instance.client;

  Future<void> saveUserProfile({
    required String name,
    required String gender,
    required double weight,
    required double height,
    required String goal,
    String? focus, // Added optional focus field
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception("User not authenticated");

    await _supabase.from('profiles').upsert({
      'id': user.id,
      'full_name': name,
      'gender': gender,
      'weight': weight,
      'height': height,
      'goal': goal,
      'focus_area': focus, // Saving the focus here
      'updated_at': DateTime.now().toIso8601String(),
    });
  }
}