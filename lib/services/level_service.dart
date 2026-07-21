import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LevelService extends ChangeNotifier {
  static const _currentLevelKey = 'lu_block_current_level';
  static const _completedLevelsKey = 'lu_block_completed_levels';
  static const _introSeenKey = 'lu_block_intro_seen';

  int _currentLevel = 1;
  int _highestUnlocked = 1;
  bool _introSeen = false;

  int get currentLevel => _currentLevel;
  int get highestUnlocked => _highestUnlocked;
  bool get introSeen => _introSeen;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _highestUnlocked = p.getInt(_completedLevelsKey) ?? 1;
    _currentLevel = p.getInt(_currentLevelKey) ?? 1;
    _introSeen = p.getBool(_introSeenKey) ?? false;
    notifyListeners();
  }

  Future<void> markIntroSeen() async {
    _introSeen = true;
    final p = await SharedPreferences.getInstance();
    await p.setBool(_introSeenKey, true);
    notifyListeners();
  }

  Future<void> setCurrentLevel(int level) async {
    _currentLevel = level;
    final p = await SharedPreferences.getInstance();
    await p.setInt(_currentLevelKey, level);
    notifyListeners();
  }

  Future<void> completeLevel(int level) async {
    final next = level + 1;
    if (next > _highestUnlocked) {
      _highestUnlocked = next;
      final p = await SharedPreferences.getInstance();
      await p.setInt(_completedLevelsKey, next);
    }
    notifyListeners();
  }

  bool isUnlocked(int level) => level <= _highestUnlocked;
}
