import 'package:shared_preferences/shared_preferences.dart';

class UserStorage {
  static Future<void> saveUser({
    required String name,
    required String gender,
    required double weight,
    required double height,
    required String goal,
    required String focus,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('name', name);
    await prefs.setString('gender', gender);
    await prefs.setDouble('weight', weight);
    await prefs.setDouble('height', height);
    await prefs.setString('goal', goal);
    await prefs.setString('focus', focus);
  }
}
