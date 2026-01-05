import 'package:shared_preferences/shared_preferences.dart';

class UserStorage {
  static const _nameKey = 'name';
  static const _genderKey = 'gender';
  static const _weightKey = 'weight';
  static const _heightKey = 'height';
  static const _goalKey = 'goal';
  static const _focusKey = 'focus';

  /// SAVE USER DATA
  static Future<void> saveUser({
    required String name,
    required String gender,
    required double weight,
    required double height,
    required String goal,
    required String focus,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, name);
    await prefs.setString(_genderKey, gender);
    await prefs.setDouble(_weightKey, weight);
    await prefs.setDouble(_heightKey, height);
    await prefs.setString(_goalKey, goal);
    await prefs.setString(_focusKey, focus);
  }

  /// ✅ GET ALL USER DATA (THIS FIXES YOUR ERROR)
  static Future<Map<String, dynamic>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString(_nameKey),
      'gender': prefs.getString(_genderKey),
      'weight': prefs.getDouble(_weightKey),
      'height': prefs.getDouble(_heightKey),
      'goal': prefs.getString(_goalKey),
      'focus': prefs.getString(_focusKey),
    };
  }

  /// CLEAR USER DATA (LOGOUT)
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
