import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_service.dart';

class ProgressService {
  static final supabase = Supabase.instance.client;

  static Future<void> addCalories(int calories) async {
    await supabase.from('progress').upsert({
      'user_id': AuthService.uid,
      'calories': calories,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  static Stream<int> caloriesStream() {
    return supabase
        .from('progress')
        .stream(primaryKey: ['user_id'])
        .eq('user_id', AuthService.uid)
        .map((rows) => rows.isEmpty ? 0 : rows.first['calories']);
  }
}
