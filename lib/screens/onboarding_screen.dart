import 'package:flutter/material.dart';
import 'get_started_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController controller = PageController();
  int index = 0;

  final pages = [
    _OnboardData(
      image: 'assets/images/1st.jpg',
      title: 'Train Smart',
      subtitle: 'Personalized workouts designed for your goals',
      color: Colors.blue,
      button: 'Next',
    ),
    _OnboardData(
      image: 'assets/images/2nd.jpg',
      title: 'Build Strength',
      subtitle: 'Get stronger every day with guided exercises',
      color: Colors.purple,
      button: 'Next',
    ),
    _OnboardData(
      image: 'assets/images/3rd.jpg',
      title: 'Transform Yourself',
      subtitle: 'Track your progress and achieve your dreams',
      color: Colors.green,
      button: "Let's Start",
    ),
  ];

  void next() async { // Added async
    if (index < pages.length - 1) {
      controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      try {
        // 1. Sign in the user anonymously
        // This triggers the StreamBuilder in main.dart to show the MainShell
        await Supabase.instance.client.auth.signInAnonymously();

        // 2. Navigate to the info gathering screen
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const GetStartedScreen()),
          );
        }
      } catch (e) {
        debugPrint("Auth Error during onboarding: $e");
        // Fallback: still try to navigate if auth fails
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const GetStartedScreen()),
          );
        }
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: controller,
            itemCount: pages.length,
            onPageChanged: (i) => setState(() => index = i),
            itemBuilder: (_, i) => _OnboardPage(data: pages[i]),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 40,
            child: SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: next,
                child: Text(pages[index].button),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  final _OnboardData data;
  const _OnboardPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: Image.asset(data.image, fit: BoxFit.cover)),
        Positioned.fill(
          child: Container(color: data.color.withOpacity(0.75)),
        ),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Text(
                data.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                data.subtitle,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ],
    );
  }
}

class _OnboardData {
  final String image, title, subtitle, button;
  final Color color;

  _OnboardData({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.button,
  });
}
