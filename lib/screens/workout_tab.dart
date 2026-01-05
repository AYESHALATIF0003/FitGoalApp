import 'package:flutter/material.dart';
import '../data/workout_data.dart';
import '../models/exercise.dart';
import '../services/workout_service.dart';

class WorkoutTab extends StatelessWidget {
  final String focus;
  const WorkoutTab({super.key, required this.focus});

  // Removed the stray }; that was here causing the error

  @override
  Widget build(BuildContext context) {
    final List<Exercise> exercises = workoutData[focus] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text("$focus Workout"),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white, // Ensures text is visible
      ),
      body: SafeArea(
        child: exercises.isEmpty
            ? const Center(
          child: Text("No exercises found"),
        )
            : ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: exercises.length,
          itemBuilder: (context, index) {
            return _exerciseCard(context, exercises[index]);
          },
        ),
      ),
    );
  }

  Widget _exerciseCard(BuildContext context, Exercise exercise) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // IMAGE
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: Image.asset(
              exercise.image,
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 160,
                color: Colors.grey[200],
                child: const Icon(Icons.fitness_center, size: 50, color: Colors.grey),
              ),
            ),
          ),

          // DETAILS
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "${exercise.sets} x ${exercise.reps}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  "Level: ${exercise.level}",
                  style: const TextStyle(
                    color: Colors.purple,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),

                // ✅ COMPLETE WORKOUT BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      try {
                        // We removed calories/duration here because your Service
                        // currently only accepts focusArea and workoutName
                        await WorkoutService().logWorkout(
                          focusArea: focus,
                          workoutName: exercise.name,
                          calories : 100,
                        );

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: Colors.green,
                              content: Text("${exercise.name} logged 💪"),
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Error saving to Supabase")),
                          );
                        }
                      }
                    },
                    child: const Text("Mark as Completed"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}