import 'package:flutter/material.dart';
import '../data/workout_data.dart';
import '../models/exercise.dart';
import '../services/workout_service.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final String focus;
  final VoidCallback onStartWorkout;
  final VoidCallback onTrackProgress;

  const HomeScreen({
    super.key,
    required this.userName,
    required this.focus,
    required this.onStartWorkout,
    required this.onTrackProgress,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // 1. Change to a nullable or empty list to avoid 'late' initialization errors
  List<Exercise> todayWorkout = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    // 2. Call the new async method
    _loadWorkoutFromSupabase();
  }

  // 3. New Async Method to fetch data from Supabase
  Future<void> _loadWorkoutFromSupabase() async {
    try {
      setState(() => loading = true);

      // We use the WorkoutService we created earlier
      final data = await WorkoutService().getExercisesByFocus(widget.focus);

      setState(() {
        todayWorkout = data;
        loading = false;
      });
    } catch (e) {
      debugPrint("Error fetching exercises: $e");
      setState(() => loading = false);

      // Optional: Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to load today's exercises")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Colors.purple),
        ),
      );
    }

    return SafeArea(
      child: RefreshIndicator(
        // 4. Added Pull-to-Refresh capability
        onRefresh: _loadWorkoutFromSupabase,
        child: SingleChildScrollView(
          // Physics ensures it's always scrollable for the RefreshIndicator to work
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),
              _quoteCard(),
              const SizedBox(height: 20),
              _todayWorkout(), // This now uses the list fetched from Supabase
              const SizedBox(height: 20),
              _quickActions(),
            ],
          ),
        ),
      ),
    );
  }

// ... Keep your _header, _quoteCard, _todayWorkout, and _quickActions as they were


  // ================= HEADER =================
  // ================= HEADER WITH BACKGROUND IMAGE =================
  Widget _header() {
    return Container(
      width: double.infinity,
      height: 200, // Fixed height for the top banner
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(
          image: AssetImage("assets/images/1st.jpg"), // Your requested image
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        // Dark overlay to make text pop
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.bottomRight,
            colors: [
              Colors.black.withOpacity(0.8),
              Colors.black.withOpacity(0.2),
            ],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end, // Aligns text to the bottom
          children: [
            Text(
              "Hi, ${widget.userName} 👋",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Today's ${widget.focus} workout",
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= QUOTE =================
  Widget _quoteCard() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            Colors.purple.shade400,
            Colors.deepPurple.shade600,
          ],
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8),
        ],
      ),
      child: const Row(
        children: [
          Icon(Icons.format_quote, color: Colors.white, size: 28),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              "Push yourself, because no one else is going to do it for you.",
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= TODAY WORKOUT =================
  Widget _todayWorkout() {
    if (todayWorkout.isEmpty) {
      return const Center(child: Text("No workout found"));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Today's Exercises",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...todayWorkout.take(3).map((ex) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 6),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    ex.image,
                    height: 60,
                    width: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                    const Icon(Icons.image_not_supported),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ex.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text("${ex.sets} x ${ex.reps} • ${ex.level}",
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ================= QUICK ACTIONS =================
  Widget _quickActions() {
    return Row(
      children: [
        _actionCard(
          title: "Start Workout",
          icon: Icons.play_arrow,
          color: Colors.green,
          onTap: widget.onStartWorkout,
        ),
        const SizedBox(width: 12),
        _actionCard(
          title: "Track Progress",
          icon: Icons.bar_chart,
          color: Colors.orange,
          onTap: widget.onTrackProgress,
        ),
      ],
    );
  }

  Widget _actionCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(.15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                title,
                style:
                TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
