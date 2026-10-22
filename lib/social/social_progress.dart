import 'package:shared_preferences/shared_preferences.dart';

class SocialProgress {
  static const String _completedKey = 'social_completed_scenarios';

  static Future<Set<String>> loadCompletedIds() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_completedKey) ?? const <String>[]).toSet();
  }

  static Future<void> markCompleted(String situationId) async {
    final prefs = await SharedPreferences.getInstance();
    final completed =
        (prefs.getStringList(_completedKey) ?? const <String>[]).toSet();
    if (completed.add(situationId)) {
      await prefs.setStringList(_completedKey, completed.toList()..sort());
    }
  }
}
