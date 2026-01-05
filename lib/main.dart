import 'package:flutter/material.dart';
import 'screens/get_started_screen.dart';
import 'screens/onboarding_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/choose_focus_screen.dart';
import 'screens/home_screen.dart';
import 'screens/workout_tab.dart';
import 'screens/progress_tab.dart';
import 'screens/profile_tab.dart';
import 'services/user_storage.dart';
import 'services/auth_service.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: "https://djleqbceoovvbqaofbqe.supabase.co",
    anonKey: 'sb_publishable_PZWL_wy93DLtfIV0yHn_xA_q3dYl8PF',
  );

  runApp(const FitGoalApp());
}

// ================= ROOT =================
class FitGoalApp extends StatelessWidget {
  const FitGoalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FitGoal',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        primarySwatch: Colors.purple,
      ),
      // Use StreamBuilder to manage the session automatically
      home: StreamBuilder<AuthState>(
        stream: Supabase.instance.client.auth.onAuthStateChange,
        builder: (context, snapshot) {
          // 1. Show a loading spinner while checking for a session
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final session = snapshot.data?.session;

          // 2. If user is logged in, show MainShell
          if (session != null) {
            // Note: In a real app, you'd fetch user profile data from Supabase here.
            // For now, we will pass default/cached values or navigate via Onboarding.
            // If your onboarding is what creates the user, this logic works.
            return const MainShell(
              userName: "User", // You can update this to fetch from a profile table
              focus: "Full Body",
              gender: "Not Set",
              weight: 0,
              height: 0,
              goal: "Health",
            );
          }

          // 3. If user is logged out, show Onboarding
          return const OnboardingScreen();
        },
      ),
    );
  }
}


// ================= MAIN SHELL =================
class MainShell extends StatefulWidget {
  final String userName;
  final String focus;
  final String gender;
  final double weight;
  final double height;
  final String goal;

  const MainShell({
    super.key,
    required this.userName,
    required this.focus,
    required this.gender,
    required this.weight,
    required this.height,
    required this.goal,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();

    _screens = [
      HomeScreen(
        userName: widget.userName,
        focus: widget.focus,
        onStartWorkout: () {
          setState(() => _currentIndex = 1);
        },
        onTrackProgress: () {
          setState(() => _currentIndex = 2);
        },
      ),
      WorkoutTab(focus: widget.focus),
      const ProgressTab(),
      ProfileTab(
        userName: widget.userName,
        gender: widget.gender,
        weight: widget.weight,
        height: widget.height,
        goal: widget.goal,
        focus: widget.focus,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.purple,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: "Workout",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: "Progress",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}