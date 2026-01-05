import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'onboarding_screen.dart';

class ProfileTab extends StatefulWidget {
  final String userName;
  final String gender;
  final double weight;
  final double height;
  final String goal;
  final String focus;

  const ProfileTab({
    super.key,
    required this.userName,
    required this.gender,
    required this.weight,
    required this.height,
    required this.goal,
    required this.focus,
  });

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  bool showPersonal = false;
  bool showWorkout = false;

  double get bmi =>
      widget.weight / ((widget.height / 100) * (widget.height / 100));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            _profileHeader(),
            const SizedBox(height: 50),
            _statsRow(),
            const SizedBox(height: 20),
            _goalCard(),
            const SizedBox(height: 20),
            _achievements(),
            const SizedBox(height: 20),
            _personalInfoDropdown(),
            const SizedBox(height: 12),
            _workoutPreferencesDropdown(),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _logoutButton(context),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ================= LOGOUT BACKEND LOGIC =================

  Widget _logoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () async {
          // 1. Show a confirmation dialog
          bool? confirmLogout = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text("Logout"),
              content: const Text("Are you sure you want to sign out?"),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text("Logout", style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          );

          // 2. If the user confirmed, perform the backend logout
          if (confirmLogout == true) {
            try {
              // Sign out from Supabase
              await Supabase.instance.client.auth.signOut();

              // 3. Navigate to Onboarding and clear the navigation history
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                      (route) => false,
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Error during logout: $e")),
                );
              }
            }
          }
        },
        child: const Text("Logout", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  // ================= REMAINING UI WIDGETS =================

  Widget _profileHeader() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 260,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/images/2nd.jpg"),
              fit: BoxFit.cover,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.purple.withOpacity(.85),
                  Colors.pink.withOpacity(.85),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -40,
          left: 0,
          right: 0,
          child: Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.purple,
                  child: Text(
                    widget.userName.isNotEmpty
                        ? widget.userName[0].toUpperCase()
                        : "U",
                    style: const TextStyle(
                      fontSize: 32,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.userName,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Chip(
                label: Text(widget.gender),
                backgroundColor: Colors.white,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _stat("Weight", "${widget.weight.toStringAsFixed(0)} kg"),
        _stat("Height", "${widget.height.toStringAsFixed(0)} cm"),
        _stat("BMI", bmi.toStringAsFixed(1)),
      ],
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }

  Widget _goalCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(colors: [Colors.blue, Colors.purple]),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Current Goal", style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 6),
            Text(widget.goal,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _achievements() {
    return _section(
      "Achievements",
      GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: const [
          Icon(Icons.local_fire_department, color: Colors.purple),
          Icon(Icons.fitness_center, color: Colors.purple),
          Icon(Icons.star, color: Colors.purple),
          Icon(Icons.emoji_events, color: Colors.purple),
        ],
      ),
    );
  }

  Widget _personalInfoDropdown() {
    return _dropdownCard(
      title: "Personal Info",
      open: showPersonal,
      onTap: () => setState(() => showPersonal = !showPersonal),
      child: Column(
        children: [
          _infoRow("Gender", widget.gender),
          _infoRow("Weight", "${widget.weight} kg"),
          _infoRow("Height", "${widget.height} cm"),
        ],
      ),
    );
  }

  Widget _workoutPreferencesDropdown() {
    return _dropdownCard(
      title: "Workout Preferences",
      open: showWorkout,
      onTap: () => setState(() => showWorkout = !showWorkout),
      child: Column(
        children: [
          _infoRow("Goal", widget.goal),
          _infoRow("Focus", widget.focus),
        ],
      ),
    );
  }

  Widget _section(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _dropdownCard({
    required String title,
    required bool open,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: Column(
          children: [
            GestureDetector(
              onTap: onTap,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Icon(open ? Icons.expand_less : Icons.expand_more),
                ],
              ),
            ),
            if (open) ...[const SizedBox(height: 12), child],
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}