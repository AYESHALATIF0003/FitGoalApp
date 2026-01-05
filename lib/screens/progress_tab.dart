import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProgressTab extends StatefulWidget {
  const ProgressTab({super.key});

  @override
  State<ProgressTab> createState() => _ProgressTabState();
}

class _ProgressTabState extends State<ProgressTab> {
  int weeklyWorkouts = 0;
  int caloriesBurned = 0;
  int totalWorkouts = 0;
  List<dynamic> workoutHistory = [];
  bool isLoading = true; // Added loading state to handle auth transitions

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;

      if (user == null) {
        if (mounted) {
          setState(() {
            isLoading = false;
            workoutHistory = [];
          });
        }
        return;
      }

      if (mounted) setState(() => isLoading = true);

      final response = await Supabase.instance.client
          .from('workout_sessions')
          .select()
          .eq('user_id', user.id)
          .order('completed_at', ascending: false);

      final workouts = response as List;

      // --- START OF CALCULATION LOGIC ---
      final now = DateTime.now();
      final weekAgo = now.subtract(const Duration(days: 7));

      int weekly = 0;
      int calories = 0;

      for (final w in workouts) {
        // Parse the date (handling both completed_at and created_at fallbacks)
        final date = DateTime.parse(w['completed_at'] ?? w['created_at']).toLocal();

        // If the workout happened in the last 7 days, increment the weekly counter
        if (date.isAfter(weekAgo)) {
          weekly++;
        }

        // Add the calories from this workout to the total
        calories += (w['calories'] ?? 0) as int;
      }
      // --- END OF CALCULATION LOGIC ---

      if (mounted) {
        setState(() {
          weeklyWorkouts = weekly;      // Now updates the UI
          caloriesBurned = calories;    // Now updates the UI
          totalWorkouts = workouts.length;
          workoutHistory = workouts;
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Progress Load Error: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show spinner while fetching or if auth is in transition
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.teal)),
      );
    }

    final progress = (weeklyWorkouts / 5).clamp(0.0, 1.0);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadProgress,
        color: Colors.teal,
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(),
                const SizedBox(height: 20),
                _statsRow(),
                const SizedBox(height: 16),
                _weeklyGoal(progress),
                const SizedBox(height: 20),
                _sectionTitle("Achievements"),
                _achievements(),
                const SizedBox(height: 24),
                _sectionTitle("Workout History"),
                _historyList(),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }
  // ================= NEW: HISTORY LIST =================
  Widget _historyList() {
    if (workoutHistory.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text(
          "No workouts logged yet. Start training to see your history!",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true, // Required to work inside SingleChildScrollView
      physics: const NeverScrollableScrollPhysics(),
      itemCount: workoutHistory.length,
      itemBuilder: (context, index) {
        final workout = workoutHistory[index];
        final date = DateTime.parse(workout['completed_at'] ?? workout['created_at']).toLocal();

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
          ),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE0F2F1),
              child: Icon(Icons.history, color: Colors.teal),
            ),
            title: Text(
              workout['workout_name'] ?? "Exercise",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text("${date.day}/${date.month}/${date.year}"),
            trailing: Text(
              "+${workout['calories']} kcal",
              style: const TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  // ================= HEADER =================
  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Colors.green, Colors.teal],
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Progress",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            "Your real fitness journey",
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  // ================= STATS =================
  Widget _statsRow() {
    return Row(
      children: [
        _statCard(
          weeklyWorkouts.toString(),
          "Workouts this week",
          Icons.fitness_center,
          Colors.purple,
        ),
        const SizedBox(width: 12),
        _statCard(
          caloriesBurned.toString(),
          "Calories burned",
          Icons.local_fire_department,
          Colors.orange,
        ),
      ],
    );
  }

  Widget _statCard(String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(.15),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  // ================= WEEKLY GOAL =================
  Widget _weeklyGoal(double progress) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Weekly Goal", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("$weeklyWorkouts / 5 workouts", style: const TextStyle(color: Colors.green)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade300,
              color: Colors.green,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            progress >= 1 ? "Goal achieved! 🎉" : "Keep going 💪",
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ================= ACHIEVEMENTS =================
  Widget _achievements() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _achievement("First Workout", Icons.star, totalWorkouts >= 1),
        _achievement("5 Workouts", Icons.fitness_center, totalWorkouts >= 5),
        _achievement("7-Day Streak", Icons.local_fire_department, weeklyWorkouts >= 7),
        _achievement("50 Workouts", Icons.emoji_events, totalWorkouts >= 50),
      ],
    );
  }

  Widget _achievement(String title, IconData icon, bool unlocked) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: unlocked ? Colors.white : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
        boxShadow: unlocked ? const [BoxShadow(color: Colors.black12, blurRadius: 8)] : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            backgroundColor: unlocked ? Colors.orange.withOpacity(.15) : Colors.grey.withOpacity(.2),
            child: Icon(icon, color: unlocked ? Colors.orange : Colors.grey),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: unlocked ? Colors.black : Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            unlocked ? "Unlocked" : "Locked",
            style: TextStyle(color: unlocked ? Colors.green : Colors.grey, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
  );
}