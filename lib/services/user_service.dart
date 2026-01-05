import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_service.dart';

class UserService {
  static final supabase = Supabase.instance.client;

  static Future<void> saveUser({
    required String name,
    required String gender,
    required double weight,
    required double height,
    required String goal,
    required String focus,
  }) async {
    await supabase.from('users').upsert({
      'id': AuthService.uid,
      'name': name,
      'gender': gender,
      'weight': weight,
      'height': height,
      'goal': goal,
      'focus': focus,
    });
  }

  static Future<Map<String, dynamic>> getUser() async {
    final res = await supabase
        .from('users')
        .select()
        .eq('id', AuthService.uid)
        .single();
    return res;
  }
}
