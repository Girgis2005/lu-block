import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'storage_service.dart';

class StreakService extends ChangeNotifier {
  static const _key = 'lu_block_streak_count';
  static const _lastDayKey = 'lu_block_streak_lastday';
  static const _claimedKey = 'lu_block_streak_claimed';
  static const List<int> rewards = [10, 25, 50, 75, 100, 200, 500];

  int _streak = 0;
  String? _lastDay;
  List<bool> _claimed = List.filled(7, false);
  final StorageService _storage = StorageService();

  int get streak => _streak;
  List<bool> get claimed => _claimed;
  int rewardForDay(int day) => rewards[day.clamp(0, 6)];

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _streak = p.getInt(_key) ?? 0;
    _lastDay = p.getString(_lastDayKey);
    final claimedRaw = p.getStringList(_claimedKey) ?? [];
    _claimed = List.generate(7, (i) => i < claimedRaw.length && claimedRaw[i] == 'true');
    _evaluateOnLoad();
    notifyListeners();
  }

  void _evaluateOnLoad() {
    final today = _todayKey();
    if (_lastDay == today) return;

    if (_lastDay == null) {
      _streak = 0;
      _claimed = List.filled(7, false);
      return;
    }

    final last = DateTime.tryParse(_lastDay!);
    final now = DateTime.now();
    if (last == null) {
      _streak = 0;
      _claimed = List.filled(7, false);
      return;
    }
    final daysSince = DateTime(now.year, now.month, now.day)
        .difference(DateTime(last.year, last.month, last.day))
        .inDays;
    if (daysSince > 1) {
      _streak = 0;
      _claimed = List.filled(7, false);
    }
  }

  Future<void> recordPlay() async {
    final today = _todayKey();
    if (_lastDay == today) return;
    _streak += 1;
    if (_streak > 7) {
      _streak = 1;
      _claimed = List.filled(7, false);
    }
    _lastDay = today;
    final p = await SharedPreferences.getInstance();
    await p.setInt(_key, _streak);
    await p.setString(_lastDayKey, today);
    notifyListeners();
  }

  Future<int> claimDay(int day) async {
    if (day < 0 || day >= 7) return 0;
    if (_claimed[day]) return 0;
    if (day >= _streak) return 0;
    _claimed = List.from(_claimed);
    _claimed[day] = true;
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_claimedKey, _claimed.map((b) => b.toString()).toList());
    final reward = rewards[day];
    final coins = await _storage.getCoins();
    await _storage.setCoins(coins + reward);
    notifyListeners();
    return reward;
  }

  String _todayKey() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day).toIso8601String();
  }
}
