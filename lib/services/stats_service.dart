import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Streak + Daily Goal + XP/Levels
class StatsService extends ChangeNotifier {
  int streak = 0, xp = 0, todayCount = 0, dailyGoal = 10;
  String _last = '';

  int get level => xp ~/ 100 + 1;
  double get levelProgress => (xp % 100) / 100;
  bool get goalReached => todayCount >= dailyGoal;

  String _d(DateTime t) => t.toIso8601String().substring(0, 10);

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    xp = p.getInt('xp') ?? 0;
    streak = p.getInt('streak') ?? 0;
    dailyGoal = p.getInt('goal') ?? 10;
    todayCount = p.getInt('today') ?? 0;
    _last = p.getString('last') ?? '';
    final now = DateTime.now();
    if (_last != _d(now)) todayCount = 0;
    if (_last.isNotEmpty &&
        _last != _d(now) &&
        _last != _d(now.subtract(const Duration(days: 1)))) {
      streak = 0;
    }
    notifyListeners();
  }

  Future<void> record(int answered, int score) async {
    final now = DateTime.now();
    final today = _d(now);
    if (_last != today) {
      streak = _last == _d(now.subtract(const Duration(days: 1))) ? streak + 1 : 1;
      todayCount = 0;
      _last = today;
    }
    todayCount += answered;
    xp += score * 10;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setInt('xp', xp);
    await p.setInt('streak', streak);
    await p.setInt('today', todayCount);
    await p.setString('last', _last);
  }

  Future<void> setGoal(int g) async {
    dailyGoal = g;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setInt('goal', g);
  }
}
