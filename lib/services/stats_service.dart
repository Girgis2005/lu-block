import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StatsService extends ChangeNotifier {
  static const _highScoreKey = 'stats_high_score';
  static const _highComboKey = 'stats_high_combo';
  static const _totalGamesKey = 'stats_total_games';
  static const _totalLinesKey = 'stats_total_lines';
  static const _totalBlocksKey = 'stats_total_blocks';
  static const _totalStarsKey = 'stats_total_stars';
  static const _totalGemsKey = 'stats_total_gems';
  static const _totalDiamondsKey = 'stats_total_diamonds';
  static const _totalFeversKey = 'stats_total_fevers';
  static const _totalPlayTimeKey = 'stats_total_play_seconds';

  int highScore = 0;
  int highCombo = 0;
  int totalGames = 0;
  int totalLines = 0;
  int totalBlocks = 0;
  int totalStars = 0;
  int totalGems = 0;
  int totalDiamonds = 0;
  int totalFevers = 0;
  int totalPlaySeconds = 0;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    highScore = p.getInt(_highScoreKey) ?? 0;
    highCombo = p.getInt(_highComboKey) ?? 0;
    totalGames = p.getInt(_totalGamesKey) ?? 0;
    totalLines = p.getInt(_totalLinesKey) ?? 0;
    totalBlocks = p.getInt(_totalBlocksKey) ?? 0;
    totalStars = p.getInt(_totalStarsKey) ?? 0;
    totalGems = p.getInt(_totalGemsKey) ?? 0;
    totalDiamonds = p.getInt(_totalDiamondsKey) ?? 0;
    totalFevers = p.getInt(_totalFeversKey) ?? 0;
    totalPlaySeconds = p.getInt(_totalPlayTimeKey) ?? 0;
    notifyListeners();
  }

  Future<void> recordGame({
    required int score,
    required int maxCombo,
    required int lines,
    required int blocks,
    required int stars,
    required int gems,
    required int diamonds,
    required int fevers,
    required int playSeconds,
  }) async {
    final p = await SharedPreferences.getInstance();
    if (score > highScore) {
      highScore = score;
      await p.setInt(_highScoreKey, score);
    }
    if (maxCombo > highCombo) {
      highCombo = maxCombo;
      await p.setInt(_highComboKey, maxCombo);
    }
    totalGames += 1;
    totalLines += lines;
    totalBlocks += blocks;
    totalStars += stars;
    totalGems += gems;
    totalDiamonds += diamonds;
    totalFevers += fevers;
    totalPlaySeconds += playSeconds;
    await p.setInt(_totalGamesKey, totalGames);
    await p.setInt(_totalLinesKey, totalLines);
    await p.setInt(_totalBlocksKey, totalBlocks);
    await p.setInt(_totalStarsKey, totalStars);
    await p.setInt(_totalGemsKey, totalGems);
    await p.setInt(_totalDiamondsKey, totalDiamonds);
    await p.setInt(_totalFeversKey, totalFevers);
    await p.setInt(_totalPlayTimeKey, totalPlaySeconds);
    notifyListeners();
  }
}
