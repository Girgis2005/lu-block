import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants.dart';
import '../services/achievements_service.dart';
import '../services/ads_service.dart';
import '../services/audio_service.dart';
import '../services/avatar_service.dart';
import '../services/lang_service.dart';
import '../services/level_service.dart';
import '../services/missions_service.dart';
import '../services/stats_service.dart';
import '../services/storage_service.dart';
import '../services/streak_service.dart';
import '../services/theme_service.dart';
import '../widgets/lucy_character.dart';
import 'achievements_screen.dart';
import 'avatar_screen.dart';
import 'game_screen.dart';
import 'levels_screen.dart';
import 'mode_selector_screen.dart';
import 'spin_wheel_screen.dart';
import 'stats_screen.dart';
import 'streak_screen.dart';
import 'missions_screen.dart';
import 'themes_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final ThemeService themeService;
  final LangService langService;
  final AudioService audioService;
  final MissionsService missionsService;
  final AdsService adsService;
  final StorageService storage;
  final LevelService levelService;
  final StreakService streakService;
  final AvatarService avatarService;
  final AchievementsService achievementsService;
  final StatsService statsService;

  const HomeScreen({
    super.key,
    required this.themeService,
    required this.langService,
    required this.audioService,
    required this.missionsService,
    required this.adsService,
    required this.storage,
    required this.levelService,
    required this.streakService,
    required this.avatarService,
    required this.achievementsService,
    required this.statsService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _highScore = 0;
  int _coins = 0;
  late AnimationController _bgCtrl;

  @override
  void initState() {
    super.initState();
    _load();
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    widget.themeService.addListener(_onChange);
    widget.langService.addListener(_onChange);
    widget.levelService.addListener(_onChange);
    widget.avatarService.addListener(_onChange);
    widget.streakService.addListener(_onChange);
    widget.achievementsService.addListener(_onChange);
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    final hs = await widget.storage.getHighScore();
    final coins = await widget.storage.getCoins();
    if (mounted) setState(() { _highScore = hs; _coins = coins; });
  }

  @override
  void dispose() {
    widget.themeService.removeListener(_onChange);
    widget.langService.removeListener(_onChange);
    widget.levelService.removeListener(_onChange);
    widget.avatarService.removeListener(_onChange);
    widget.streakService.removeListener(_onChange);
    widget.achievementsService.removeListener(_onChange);
    _bgCtrl.dispose();
    super.dispose();
  }

  void _play([GameMode mode = GameMode.classic]) async {
    if (mode == GameMode.levels) {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => LevelsScreen(
        themeService: widget.themeService,
        langService: widget.langService,
        audioService: widget.audioService,
        missionsService: widget.missionsService,
        adsService: widget.adsService,
        storage: widget.storage,
        levels: widget.levelService,
        achievementsService: widget.achievementsService,
        avatarService: widget.avatarService,
        statsService: widget.statsService,
      )));
      _load();
      return;
    }
    widget.achievementsService.increment(AchievementType.totalGames, 1);
    await Navigator.push(context, MaterialPageRoute(builder: (_) => GameScreen(
      themeService: widget.themeService,
      langService: widget.langService,
      audioService: widget.audioService,
      missionsService: widget.missionsService,
      adsService: widget.adsService,
      storage: widget.storage,
      mode: mode,
      achievementsService: widget.achievementsService,
      avatarService: widget.avatarService,
      statsService: widget.statsService,
    )));
    _load();
  }

  void _openSpinWheel() {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => SpinWheelScreen(
        themeService: widget.themeService,
        langService: widget.langService,
        storage: widget.storage,
      ),
    )).then((_) => _load());
  }

  void _showModeSelector() async {
    final mode = await Navigator.push<GameMode>(context, MaterialPageRoute(
      builder: (_) => ModeSelectorScreen(
        themeService: widget.themeService,
        langService: widget.langService,
      ),
    ));
    if (mode != null && mounted) {
      _play(mode);
    }
  }


  @override
  Widget build(BuildContext context) {
    final theme = widget.themeService.current;
    final lang = widget.langService;

    return Directionality(
      textDirection: lang.direction,
      child: Scaffold(
        backgroundColor: theme.background,
        body: SafeArea(
          child: Stack(
            children: [
              _buildAnimatedBg(theme),
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(theme, lang),
                    const SizedBox(height: 16),
                    _buildHero(theme, lang),
                    const SizedBox(height: 16),
                    _buildAdventureBanner(theme, lang),
                    const SizedBox(height: 10),
                    _buildPlayButton(theme, lang),
                    const SizedBox(height: 14),
                    _buildMenuGrid(theme, lang),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedBg(theme) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _bgCtrl,
          builder: (context, _) {
            return CustomPaint(
              painter: _BgBlobPainter(t: _bgCtrl.value, color: theme.accent),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(theme, LangService lang) {
    return Row(
      children: [
        _buildStatPill(
          icon: Icons.emoji_events_rounded,
          label: '$_highScore',
          color: const Color(0xFFFFD700),
        ),
        const SizedBox(width: 10),
        _buildStatPill(
          icon: Icons.monetization_on_rounded,
          label: '$_coins',
          color: const Color(0xFFFFC107),
        ),
        const Spacer(),
        IconButton(
          onPressed: () async {
            await lang.toggle();
            setState(() {});
          },
          icon: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: theme.boardBg.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.accent.withValues(alpha: 0.4)),
            ),
            child: Text(
              lang.isArabic ? 'EN' : 'AR',
              style: GoogleFonts.poppins(
                color: theme.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatPill({required IconData icon, required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(theme, LangService lang) {
    return Column(
      children: [
        LucyCharacter(
          avatar: widget.avatarService.selected,
          mood: LucyMood.cheering,
          size: 100,
          speech: lang.t('يلا نلعب!', "Let's play!"),
        ),
        const SizedBox(height: 8),
        ShaderMask(
          shaderCallback: (rect) => LinearGradient(
            colors: [theme.accent, theme.blockColors.first],
          ).createShader(rect),
          child: Text(
            'LU BLOCK',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAdventureBanner(theme, LangService lang) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _play(GameMode.levels),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF6B9D), Color(0xFF7C4DFF)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF6B9D).withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            LucyCharacter(avatar: widget.avatarService.selected, mood: LucyMood.cheering, size: 56),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lang.t('🌟 المغامرة', '🌟 Adventure'),
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    lang.t(
                      'ساعد لوسي تبني قريتها — ${widget.levelService.highestUnlocked - 1}/30',
                      "Help Lucy rebuild — ${widget.levelService.highestUnlocked - 1}/30",
                    ),
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 28),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayButton(theme, LangService lang) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _showModeSelector,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [theme.accent, theme.blockColors[3 % theme.blockColors.length]],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: theme.accent.withValues(alpha: 0.45),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
            const SizedBox(width: 6),
            Text(
              lang.t('العب الآن', 'QUICK PLAY'),
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String label,
    required theme,
    required VoidCallback onTap,
    int? badge,
    bool badgeIsHot = false,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.boardBg.withValues(alpha: 0.85),
              theme.boardBg.withValues(alpha: 0.55),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: theme.accent.withValues(alpha: 0.35)),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                Icon(icon, color: theme.accent, size: 26),
                const SizedBox(height: 4),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            if (badge != null && badge > 0)
              Positioned(
                top: -4, right: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: badgeIsHot
                          ? [const Color(0xFFFF9100), const Color(0xFFFF1744)]
                          : [const Color(0xFFFF1744), const Color(0xFFD500F9)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: (badgeIsHot ? const Color(0xFFFF9100) : const Color(0xFFFF1744))
                            .withValues(alpha: 0.5),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (badgeIsHot) ...[
                        const Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 10),
                        const SizedBox(width: 2),
                      ],
                      Text(
                        '$badge',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuGrid(theme, LangService lang) {
    final tiles = <_MenuTile>[
      _MenuTile(Icons.casino_rounded, lang.t('عجلة الحظ', 'Daily Spin'), _openSpinWheel),
      _MenuTile(Icons.local_fire_department_rounded,
          lang.t('السلسلة', 'Streak'), () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => StreakScreen(
                themeService: widget.themeService,
                langService: widget.langService,
                streakService: widget.streakService,
              ))),
          badge: widget.streakService.streak > 0 ? widget.streakService.streak : null,
          badgeIsHot: true),
      _MenuTile(Icons.flag_rounded, lang.t('المهام', 'Missions'),
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => MissionsScreen(
                missionsService: widget.missionsService,
                themeService: widget.themeService,
                langService: widget.langService,
                storage: widget.storage,
                adsService: widget.adsService,
              ))).then((_) => _load())),
      _MenuTile(Icons.emoji_events_rounded,
          lang.t('الإنجازات', 'Achievements'),
          () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => AchievementsScreen(
                achievements: widget.achievementsService,
                themeService: widget.themeService,
                langService: widget.langService,
              ))).then((_) => _load()),
          badge: widget.achievementsService.unclaimedCount()),
      _MenuTile(Icons.face_rounded, lang.t('شخصيات', 'Avatars'),
          () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => AvatarScreen(
                avatarService: widget.avatarService,
                levelService: widget.levelService,
                themeService: widget.themeService,
                langService: widget.langService,
              )))),
      _MenuTile(Icons.palette_rounded, lang.t('الثيمات', 'Themes'),
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => ThemesScreen(
                themeService: widget.themeService,
                langService: widget.langService,
              )))),
      _MenuTile(Icons.bar_chart_rounded, lang.t('إحصائيات', 'Stats'),
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => StatsScreen(
                stats: widget.statsService,
                themeService: widget.themeService,
                langService: widget.langService,
              )))),
      _MenuTile(Icons.settings_rounded, lang.t('إعدادات', 'Settings'),
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsScreen(
                audioService: widget.audioService,
                langService: widget.langService,
              )))),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tiles.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (_, i) {
        final t = tiles[i];
        return _buildMenuTile(
          icon: t.icon,
          label: t.label,
          theme: theme,
          onTap: t.onTap,
          badge: t.badge,
          badgeIsHot: t.badgeIsHot,
        );
      },
    );
  }
}

class _MenuTile {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int? badge;
  final bool badgeIsHot;
  _MenuTile(this.icon, this.label, this.onTap, {this.badge, this.badgeIsHot = false});
}

class _BgBlobPainter extends CustomPainter {
  final double t;
  final Color color;

  _BgBlobPainter({required this.t, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60);
    final cx1 = size.width * (0.2 + 0.2 * sin(t * pi * 2));
    final cy1 = size.height * (0.3 + 0.1 * cos(t * pi * 2));
    canvas.drawCircle(Offset(cx1, cy1), 120, paint);
    final cx2 = size.width * (0.8 + 0.15 * cos(t * pi * 2));
    final cy2 = size.height * (0.7 + 0.1 * sin(t * pi * 2));
    canvas.drawCircle(Offset(cx2, cy2), 150, paint);
  }

  @override
  bool shouldRepaint(covariant _BgBlobPainter old) => old.t != t;
}
