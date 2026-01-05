import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/exercise.dart';
import 'package:flutter/foundation.dart'; // This defines debugPrint

class WorkoutService {
  final _supabase = Supabase.instance.client;

  // This name must match what you call in HomeScreen
  Future<List<Exercise>> getExercisesByFocus(String focus) async {
    try {
      final response = await _supabase
          .from('exercises')
          .select()
          .eq('focus_area', focus);

      return (response as List).map((e) => Exercise.fromMap(e)).toList();
    } catch (e) {
      debugPrint("Error fetching exercises: $e");
      return [];
    }
  }

  // Adding the missing logWorkout method
  Future<void> logWorkout({
    required String focusArea,
    required String workoutName,
    int calories = 0
  }) async {
    // 1. Safety Guard: Define user first
    final user = _supabase.auth.currentUser;

    // 2. Auth Check: If no user, exit quietly instead of throwing an error
    if (user == null) {
      debugPrint("LogWorkout skipped: No authenticated user found.");
      return;
    }

    // 3. Database Operation: Use _supabase (not supabase)
    try {
      await _supabase.from('workout_sessions').insert({
        'user_id': user.id,
        'focus_area': focusArea,
        'workout_name': workoutName,
        'calories': calories,
        'completed_at': DateTime.now().toIso8601String(),
      });
      debugPrint("Workout logged successfully!");
    } catch (e) {
      debugPrint("Error inserting workout log: $e");
    }
  }
}