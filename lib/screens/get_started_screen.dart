import 'package:flutter/material.dart';
import 'choose_focus_screen.dart';
import '../services/database_service.dart';

class GetStartedScreen extends StatefulWidget {
  const GetStartedScreen({super.key});

  @override
  State<GetStartedScreen> createState() => _GetStartedScreenState();
}

class _GetStartedScreenState extends State<GetStartedScreen> {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController weightCtrl =
  TextEditingController(text: "60");
  final TextEditingController heightCtrl =
  TextEditingController(text: "165");

  String gender = "Female";
  String goal = "Build Strength";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FB),
      body: SafeArea(
        child: Column(
          children: [
            /// 🔹 SCROLLABLE CONTENT
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // 👤 ICON
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.purple,
                      child: Icon(Icons.person, color: Colors.white),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      "Let's Get Started",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),
                    const Text(
                      "Tell us about yourself to personalize your experience",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 30),

                    // 🧾 NAME
                    _card(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("What's your name?"),
                          const SizedBox(height: 8),
                          TextField(
                            controller: nameCtrl,
                            decoration: _input("Enter your name"),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 🚻 GENDER
                    _card(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Gender"),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _genderBtn("Female"),
                              const SizedBox(width: 12),
                              _genderBtn("Male"),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ⚖ WEIGHT + HEIGHT
                    _card(
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: weightCtrl,
                              keyboardType: TextInputType.number,
                              decoration: _input("Weight (kg)"),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: heightCtrl,
                              keyboardType: TextInputType.number,
                              decoration: _input("Height (cm)"),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 🎯 GOAL
                    _card(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("What's your goal?"),
                          const SizedBox(height: 12),
                          _goalTile("Build Strength"),
                          _goalTile("Lose Weight"),
                          _goalTile("Stay Fit & Healthy"),
                          _goalTile("Improve Flexibility"),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            /// 🔹 FIXED CONTINUE BUTTON (ALWAYS VISIBLE)
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  // Inside your ElevatedButton onPressed:
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Please enter your name")),
                      );
                      return;
                    }

                    // 1. Save to Backend
                    try {
                      await DatabaseService().saveUserProfile(
                        name: nameCtrl.text.trim(),
                        gender: gender,
                        weight: double.tryParse(weightCtrl.text) ?? 0.0,
                        height: double.tryParse(heightCtrl.text) ?? 0.0,
                        goal: goal,
                      );

                      // 2. Navigate and PASS ALL DATA to the next screen
                      if (mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChooseFocusScreen(
                              userName: nameCtrl.text.trim(),
                              gender: gender, // <-- This was missing
                              weight: double.tryParse(weightCtrl.text) ?? 0.0, // <-- This was missing
                              height: double.tryParse(heightCtrl.text) ?? 0.0, // <-- This was missing
                              goal: goal, // <-- This was missing
                            ),
                          ),
                        );
                      }
                    } catch (e) {
                      print("Error: $e");
                    }
                  },
                  child: const Text(
                    "Continue",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= HELPERS =================

  Widget _card(Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 10),
        ],
      ),
      child: child,
    );
  }

  InputDecoration _input(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF6F7FB),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _genderBtn(String text) {
    final selected = gender == text;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => gender = text),
        child: Container(
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? Colors.purple : Colors.grey.shade300,
            ),
            color:
            selected ? Colors.purple.withOpacity(.1) : Colors.white,
          ),
          child: Text(
            text,
            style: TextStyle(
              color: selected ? Colors.purple : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _goalTile(String text) {
    final selected = goal == text;
    return GestureDetector(
      onTap: () => setState(() => goal = text),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? Colors.purple : Colors.grey.shade300,
          ),
          color:
          selected ? Colors.purple.withOpacity(.1) : Colors.white,
        ),
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: selected ? Colors.purple : Colors.black,
          ),
        ),
      ),
    );
  }
}
