import 'dart:async';
import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../services/progress_service.dart';
import '../models/workout_log.dart';


class ExerciseDetail extends StatefulWidget {
  final Exercise exercise;

  const ExerciseDetail({
    super.key,
    required this.exercise,
  });

  @override
  State<ExerciseDetail> createState() => _ExerciseDetailState();
}

class _ExerciseDetailState extends State<ExerciseDetail> {
  Timer? _timer;
  late int secondsLeft;
  bool isRunning = false;

  @override
  void initState() {
    super.initState();
    secondsLeft = widget.exercise.duration;
  }

  void startTimer() {
    if (isRunning) return;

    setState(() => isRunning = true);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        if (secondsLeft > 0) {
          secondsLeft--;
        } else {
          timer.cancel();
          isRunning = false;
        }
      });
    });
  }

  void resetTimer() {
    _timer?.cancel();
    setState(() {
      secondsLeft = widget.exercise.duration;
      isRunning = false;
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // 🔥 VERY IMPORTANT
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;

    return Scaffold(
      appBar: AppBar(
        title: Text(exercise.name),
        backgroundColor: Colors.purple,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ================= IMAGE =================
            Container(
              height: 260,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
              ),
              child: Image.asset(
                exercise.image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(Icons.image_not_supported,
                      size: 80, color: Colors.grey),
                ),
              ),
            ),

            // ================= INFO =================
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Level: ${exercise.level}",
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Sets: ${exercise.sets}",
                      style: const TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 30),

                    // ================= TIMER =================
                    Center(
                      child: Text(
                        _formatTime(secondsLeft),
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // ================= BUTTONS =================
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              await ProgressService.addWorkout(
                                WorkoutLog(
                                  date: DateTime.now(),
                                  calories: 200,
                                  duration: 20,
                                ),
                              );

                              Navigator.pop(context);
                            },

                            child: const Text("Start"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: resetTimer,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text("Reset"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= FORMAT TIME =================
  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }
}
