import 'package:flutter/material.dart';
import '../services/user_storage.dart';
import '../main.dart'; // for MainShell
import '../services/database_service.dart';

class ChooseFocusScreen extends StatelessWidget {
  final String userName;
  final String gender;
  final double weight;
  final double height;
  final String goal;

  const ChooseFocusScreen({
    super.key,
    required this.userName,
    required this.gender,
    required this.weight,
    required this.height,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Choose Focus"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 🔹 TOP IMAGE
          Container(
            height: 220,
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              image: const DecorationImage(
                image: AssetImage("assets/images/4th.jpg"),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // 🔹 FOCUS GRID
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _focusTile(context, "Arms", Icons.fitness_center),
                _focusTile(context, "Legs", Icons.directions_run),
                _focusTile(context, "Core", Icons.self_improvement),
                _focusTile(context, "Back", Icons.accessibility_new),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _focusTile(BuildContext context, String title, IconData icon) {
    return GestureDetector(
        onTap: () async {
          try {
            // 1. SAVE TO SUPABASE
            // We pass all the data collected from the previous screen + the new 'focus'
            await DatabaseService().saveUserProfile(
              name: userName,
              gender: gender,
              weight: weight,
              height: height,
              goal: goal,
              focus: title, // This is "Arms", "Legs", etc.
            );

            // 2. GO TO MAIN APP
            if (context.mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => MainShell(
                    userName: userName,
                    focus: title,
                    gender: gender,
                    weight: weight,
                    height: height,
                    goal: goal,
                  ),
                ),
              );
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Failed to save focus: $e")),
              );
            }
          }
        },
        // ... rest of your UI code


      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.purple, Colors.pink],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 6),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: Colors.white,
              radius: 30,
              child: Icon(icon, color: Colors.purple, size: 30),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
