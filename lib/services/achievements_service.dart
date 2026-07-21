import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'storage_service.dart';

enum AchievementType {
  totalLines,
  totalStars,
  totalGems,
  totalDiamonds,
  totalCombo,
  totalScore,
  totalGames,
  levelsBeaten,
  fevers,
  perfectClears,
}

class Achievement {
  final String id;
  final AchievementType type;
  final int target;
  final int reward;
  final String nameEn;
  final String nameAr;

  const Achievement({
    required this.id,
    required this.type,
    required this.target,
    required this.reward,
    required this.nameEn,
    required this.nameAr,
  });

  IconData icon() {
    switch (type) {
      case AchievementType.totalLines: return Icons.grid_view_rounded;
      case AchievementType.totalStars: return Icons.star_rounded;
      case AchievementType.totalGems: return Icons.diamond_rounded;
      case AchievementType.totalDiamonds: return Icons.auto_awesome_rounded;
      case AchievementType.totalCombo: return Icons.local_fire_department_rounded;
      case AchievementType.totalScore: return Icons.bolt_rounded;
      case AchievementType.totalGames: return Icons.sports_esports_rounded;
      case AchievementType.levelsBeaten: return Icons.flag_rounded;
      case AchievementType.fevers: return Icons.whatshot_rounded;
      case AchievementType.perfectClears: return Icons.star_border_purple500_rounded;
    }
  }

  Color color() {
    switch (type) {
      case AchievementType.totalStars: return const Color(0xFFFFD700);
      case AchievementType.totalGems: return const Color(0xFF00E5FF);
      case AchievementType.totalDiamonds: return const Color(0xFFD500F9);
      case AchievementType.totalLines: return const Color(0xFF00C853);
      case AchievementType.totalCombo: return const Color(0xFFFF1744);
      case AchievementType.totalScore: return const Color(0xFFFF9100);
      case AchievementType.totalGames: return const Color(0xFF00BFA5);
      case AchievementType.levelsBeaten: return const Color(0xFF7C4DFF);
      case AchievementType.fevers: return const Color(0xFFE91E63);
      case AchievementType.perfectClears: return const Color(0xFFFFEB3B);
    }
  }
}

class AchievementsService extends ChangeNotifier {
  static const _claimedKey = 'lu_block_ach_claimed';
  static const _statsPrefix = 'lu_block_ach_stat_';

  static const List<Achievement> all = [
    Achievement(id: 'lines10', type: AchievementType.totalLines, target: 10, reward: 50, nameEn: 'Beginner Sweeper', nameAr: 'كنّاس مبتدئ'),
    Achievement(id: 'lines50', type: AchievementType.totalLines, target: 50, reward: 100, nameEn: 'Line Master', nameAr: 'بطل السطور'),
    Achievement(id: 'lines200', type: AchievementType.totalLines, target: 200, reward: 250, nameEn: 'Line Legend', nameAr: 'أسطورة السطور'),
    Achievement(id: 'lines500', type: AchievementType.totalLines, target: 500, reward: 500, nameEn: 'Sweep King', nameAr: 'ملك الكنس'),
    Achievement(id: 'stars20', type: AchievementType.totalStars, target: 20, reward: 50, nameEn: 'Stargazer', nameAr: 'مراقب النجوم'),
    Achievement(id: 'stars100', type: AchievementType.totalStars, target: 100, reward: 150, nameEn: 'Star Collector', nameAr: 'جامع النجوم'),
    Achievement(id: 'stars500', type: AchievementType.totalStars, target: 500, reward: 500, nameEn: 'Cosmic Hero', nameAr: 'بطل الكون'),
    Achievement(id: 'gems15', type: AchievementType.totalGems, target: 15, reward: 60, nameEn: 'Gem Hunter', nameAr: 'صياد الجواهر'),
    Achievement(id: 'gems75', type: AchievementType.totalGems, target: 75, reward: 200, nameEn: 'Gemologist', nameAr: 'خبير الجواهر'),
    Achievement(id: 'gems300', type: AchievementType.totalGems, target: 300, reward: 600, nameEn: 'Treasure Lord', nameAr: 'سيد الكنوز'),
    Achievement(id: 'diamonds10', type: AchievementType.totalDiamonds, target: 10, reward: 100, nameEn: 'Diamond Finder', nameAr: 'مكتشف الماس'),
    Achievement(id: 'diamonds50', type: AchievementType.totalDiamonds, target: 50, reward: 300, nameEn: 'Diamond King', nameAr: 'ملك الماس'),
    Achievement(id: 'diamonds150', type: AchievementType.totalDiamonds, target: 150, reward: 800, nameEn: 'Diamond Empress', nameAr: 'إمبراطور الماس'),
    Achievement(id: 'combo3', type: AchievementType.totalCombo, target: 3, reward: 50, nameEn: 'First Combo', nameAr: 'أول كومبو'),
    Achievement(id: 'combo20', type: AchievementType.totalCombo, target: 20, reward: 150, nameEn: 'Combo Wizard', nameAr: 'ساحر الكومبو'),
    Achievement(id: 'combo100', type: AchievementType.totalCombo, target: 100, reward: 500, nameEn: 'Combo God', nameAr: 'إله الكومبو'),
    Achievement(id: 'score5k', type: AchievementType.totalScore, target: 5000, reward: 80, nameEn: 'Five Thousand', nameAr: 'خمسة آلاف'),
    Achievement(id: 'score25k', type: AchievementType.totalScore, target: 25000, reward: 200, nameEn: 'Score Hunter', nameAr: 'صياد النقاط'),
    Achievement(id: 'score100k', type: AchievementType.totalScore, target: 100000, reward: 600, nameEn: 'Centurion', nameAr: 'صاحب المئة الألف'),
    Achievement(id: 'games10', type: AchievementType.totalGames, target: 10, reward: 50, nameEn: 'Just Started', nameAr: 'بداية الطريق'),
    Achievement(id: 'games50', type: AchievementType.totalGames, target: 50, reward: 150, nameEn: 'Regular', nameAr: 'لاعب متفرغ'),
    Achievement(id: 'games200', type: AchievementType.totalGames, target: 200, reward: 400, nameEn: 'Veteran', nameAr: 'لاعب محترف'),
    Achievement(id: 'lvl5', type: AchievementType.levelsBeaten, target: 5, reward: 75, nameEn: "Lucy's Friend", nameAr: 'صاحب لوسي'),
    Achievement(id: 'lvl15', type: AchievementType.levelsBeaten, target: 15, reward: 200, nameEn: 'Village Builder', nameAr: 'بنّاء القرية'),
    Achievement(id: 'lvl30', type: AchievementType.levelsBeaten, target: 30, reward: 1000, nameEn: 'Legend of the Village', nameAr: 'أسطورة القرية'),
  ];

  final Map<AchievementType, int> _stats = {};
  Set<String> _claimed = {};
  final StorageService _storage = StorageService();

  int statFor(AchievementType type) => _stats[type] ?? 0;
  bool isClaimed(String id) => _claimed.contains(id);
  bool isDone(Achievement a) => statFor(a.type) >= a.target;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _claimed = (p.getStringList(_claimedKey) ?? []).toSet();
    for (final t in AchievementType.values) {
      _stats[t] = p.getInt('$_statsPrefix${t.index}') ?? 0;
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_claimedKey, _claimed.toList());
    for (final entry in _stats.entries) {
      await p.setInt('$_statsPrefix${entry.key.index}', entry.value);
    }
  }

  Future<void> increment(AchievementType type, int amount) async {
    if (amount <= 0) return;
    _stats[type] = (_stats[type] ?? 0) + amount;
    await _save();
    notifyListeners();
  }

  Future<void> setStat(AchievementType type, int value) async {
    final current = _stats[type] ?? 0;
    if (value > current) {
      _stats[type] = value;
      await _save();
      notifyListeners();
    }
  }

  Future<int> claim(String id) async {
    final a = all.firstWhere((x) => x.id == id, orElse: () => all.first);
    if (_claimed.contains(id)) return 0;
    if (!isDone(a)) return 0;
    _claimed.add(id);
    final coins = await _storage.getCoins();
    await _storage.setCoins(coins + a.reward);
    await _save();
    notifyListeners();
    return a.reward;
  }

  int unclaimedCount() {
    return all.where((a) => isDone(a) && !isClaimed(a.id)).length;
  }
}
