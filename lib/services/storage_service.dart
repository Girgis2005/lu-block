import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _highScoreKey = 'lu_block_high_score';
  static const _coinsKey = 'lu_block_coins';
  static const _streakKey = 'lu_block_streak';
  static const _lastPlayKey = 'lu_block_last_play';
  static const _themeKey = 'lu_block_theme';
  static const _langKey = 'lu_block_lang';
  static const _soundKey = 'lu_block_sound';
  static const _hapticsKey = 'lu_block_haptics';
  static const _missionsKey = 'lu_block_missions';
  static const _missionsDateKey = 'lu_block_missions_date';

  Future<int> getHighScore() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt(_highScoreKey) ?? 0;
  }

  Future<void> setHighScore(int v) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(_highScoreKey, v);
  }

  Future<int> getCoins() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt(_coinsKey) ?? 0;
  }

  Future<void> setCoins(int v) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(_coinsKey, v);
  }

  Future<int> getStreak() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt(_streakKey) ?? 0;
  }

  Future<void> setStreak(int v) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(_streakKey, v);
  }

  Future<String?> getLastPlayDate() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_lastPlayKey);
  }

  Future<void> setLastPlayDate(String v) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_lastPlayKey, v);
  }

  Future<int> getThemeIndex() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt(_themeKey) ?? 0;
  }

  Future<void> setThemeIndex(int v) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(_themeKey, v);
  }

  Future<String> getLang() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_langKey) ?? 'en';
  }

  Future<void> setLang(String v) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_langKey, v);
  }

  Future<bool> getSound() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_soundKey) ?? true;
  }

  Future<void> setSound(bool v) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_soundKey, v);
  }

  Future<bool> getHaptics() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_hapticsKey) ?? true;
  }

  Future<void> setHaptics(bool v) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_hapticsKey, v);
  }

  Future<List<String>> getMissionsRaw() async {
    final p = await SharedPreferences.getInstance();
    return p.getStringList(_missionsKey) ?? [];
  }

  Future<void> setMissionsRaw(List<String> v) async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_missionsKey, v);
  }

  Future<String?> getMissionsDate() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_missionsDateKey);
  }

  Future<void> setMissionsDate(String v) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_missionsDateKey, v);
  }
}
