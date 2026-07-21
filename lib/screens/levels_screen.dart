import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants.dart';
import '../models/level.dart';
import '../services/achievements_service.dart';
import '../services/ads_service.dart';
import '../services/audio_service.dart';
import '../services/avatar_service.dart';
import '../services/lang_service.dart';
import '../services/level_service.dart';
import '../services/missions_service.dart';
import '../services/stats_service.dart';
import '../services/storage_service.dart';
import '../services/theme_service.dart';
import '../widgets/lucy_character.dart';
import 'game_screen.dart';

class LevelsScreen extends StatefulWidget {
  final ThemeService themeService;
  final LangService langService;
  final AudioService audioService;
  final MissionsService missionsService;
  final AdsService adsService;
  final StorageService storage;
  final LevelService levels;
  final AchievementsService? achievementsService;
  final AvatarService? avatarService;
  final StatsService? statsService;

  const LevelsScreen({
    super.key,
    required this.themeService,
    required this.langService,
    required this.audioService,
    required this.missionsService,
    required this.adsService,
    required this.storage,
    required this.levels,
    this.achievementsService,
    this.avatarService,
    this.statsService,
  });

  @override
  State<LevelsScreen> createState() => _LevelsScreenState();
}

class _LevelsScreenState extends State<LevelsScreen> {
  @override
  void initState() {
    super.initState();
    widget.levels.addListener(_onChange);
  }

  @override
  void dispose() {
    widget.levels.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  void _play(int levelNumber) {
    widget.achievementsService?.increment(AchievementType.totalGames, 1);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          themeService: widget.themeService,
          langService: widget.langService,
          audioService: widget.audioService,
          missionsService: widget.missionsService,
          adsService: widget.adsService,
          storage: widget.storage,
          mode: GameMode.levels,
          levelService: widget.levels,
          levelNumber: levelNumber,
          achievementsService: widget.achievementsService,
          avatarService: widget.avatarService,
          statsService: widget.statsService,
        ),
      ),
    ).then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.themeService.current;
    final lang = widget.langService;
    return Directionality(
      textDirection: lang.direction,
      child: Scaffold(
        backgroundColor: theme.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: theme.accent),
          title: Text(
            lang.t('قرية لوسي', "Lucy's Village"),
            style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: theme.accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${widget.levels.highestUnlocked - 1}/${Levels.all.length}',
                    style: GoogleFonts.poppins(
                      color: theme.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildVillagePreview(theme, lang),
            const SizedBox(height: 16),
            ...Levels.all.map((lvl) => _buildLevelTile(lvl, theme, lang)),
          ],
        ),
      ),
    );
  }

  Widget _buildVillagePreview(GameTheme theme, LangService lang) {
    final completed = widget.levels.highestUnlocked - 1;
    final total = Levels.all.length;
    final progress = (completed / total).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.accent.withValues(alpha: 0.15),
            theme.accent.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              LucyCharacter(avatar: widget.avatarService?.selected ?? AvatarType.lucy, mood: LucyMood.cheering, size: 70),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lang.t('قرية لوسي', "Lucy's Village"),
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lang.t(
                        'أنت بنيت $completed/$total',
                        'You built $completed/$total',
                      ),
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: theme.emptyCell,
              valueColor: AlwaysStoppedAnimation(theme.accent),
            ),
          ),
          const SizedBox(height: 12),
          _buildVillageVisual(theme, completed),
        ],
      ),
    );
  }

  Widget _buildVillageVisual(GameTheme theme, int completed) {
    final buildings = ['🏡', '🌳', '🏠', '🌷', '🏘️', '⛲', '🏪', '🌸', '🏰', '🏰', '🛖', '🌹', '🏠', '🌲', '🌷', '🏛️', '🏯', '🎡', '🌷', '🎆', '🌾', '🏫', '🔮', '🌲', '💎', '🔭', '🌳', '🏛️', '🏰', '👑'];
    return Container(
      height: 80,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        alignment: WrapAlignment.center,
        children: List.generate(completed.clamp(0, buildings.length), (i) {
          return Text(buildings[i], style: const TextStyle(fontSize: 22));
        }),
      ),
    );
  }

  Widget _buildLevelTile(Level lvl, GameTheme theme, LangService lang) {
    final unlocked = widget.levels.isUnlocked(lvl.number);
    final completed = lvl.number < widget.levels.highestUnlocked;
    final isBoss = lvl.number == 10 || lvl.number == 20 || lvl.number == 30;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: unlocked ? () => _play(lvl.number) : null,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: unlocked
                  ? theme.boardBg.withValues(alpha: 0.7)
                  : theme.boardBg.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: completed
                    ? const Color(0xFF00C853)
                    : isBoss
                        ? const Color(0xFFFF1744).withValues(alpha: unlocked ? 0.7 : 0.3)
                        : theme.accent.withValues(alpha: unlocked ? 0.3 : 0.1),
                width: completed || isBoss ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: isBoss
                            ? const Color(0xFFFF1744).withValues(alpha: 0.2)
                            : theme.accent.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: !unlocked
                            ? const Icon(Icons.lock_rounded, color: Colors.white54)
                            : Text(
                                '${lvl.number}',
                                style: GoogleFonts.poppins(
                                  color: isBoss ? const Color(0xFFFF1744) : theme.accent,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                ),
                              ),
                      ),
                    ),
                    if (completed)
                      const Positioned(
                        bottom: 0, right: 0,
                        child: CircleAvatar(
                          radius: 10,
                          backgroundColor: Color(0xFF00C853),
                          child: Icon(Icons.check, color: Colors.white, size: 14),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            lang.t('ليفل ${lvl.number}', 'Level ${lvl.number}'),
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          if (isBoss) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF1744),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'BOSS',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (unlocked)
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: lvl.goals.map((g) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: g.color().withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(g.icon(), color: g.color(), size: 12),
                                  const SizedBox(width: 3),
                                  Text(
                                    lang.isArabic ? g.labelAr() : g.labelEn(),
                                    style: GoogleFonts.poppins(
                                      color: g.color(),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        )
                      else
                        Text(
                          lang.t('اكمل الليفل اللي قبله', 'Beat the previous level'),
                          style: GoogleFonts.poppins(
                            color: Colors.white38,
                            fontSize: 11,
                          ),
                        ),
                    ],
                  ),
                ),
                if (unlocked)
                  Icon(Icons.play_circle_fill_rounded, color: theme.accent, size: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
