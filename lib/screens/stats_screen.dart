import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/lang_service.dart';
import '../services/stats_service.dart';
import '../services/theme_service.dart';
import '../widgets/lucy_character.dart';

class StatsScreen extends StatelessWidget {
  final StatsService stats;
  final ThemeService themeService;
  final LangService langService;

  const StatsScreen({
    super.key,
    required this.stats,
    required this.themeService,
    required this.langService,
  });

  String _formatTime(int seconds) {
    if (seconds < 60) return '${seconds}s';
    final m = seconds ~/ 60;
    if (m < 60) return '${m}m';
    final h = m ~/ 60;
    return '${h}h ${m % 60}m';
  }

  @override
  Widget build(BuildContext context) {
    final theme = themeService.current;
    final lang = langService;

    final tiles = [
      _StatTile(Icons.emoji_events_rounded, lang.t('أعلى نقاط', 'Best Score'), '${stats.highScore}', const Color(0xFFFFD700)),
      _StatTile(Icons.local_fire_department_rounded, lang.t('أعلى كومبو', 'Best Combo'), 'x${stats.highCombo}', const Color(0xFFFF1744)),
      _StatTile(Icons.sports_esports_rounded, lang.t('عدد اللعبات', 'Games Played'), '${stats.totalGames}', const Color(0xFF00BFA5)),
      _StatTile(Icons.grid_view_rounded, lang.t('سطور كاملة', 'Lines Cleared'), '${stats.totalLines}', const Color(0xFF00C853)),
      _StatTile(Icons.add_box_rounded, lang.t('بلوكات حُطّت', 'Blocks Placed'), '${stats.totalBlocks}', const Color(0xFF7C4DFF)),
      _StatTile(Icons.star_rounded, lang.t('نجوم', 'Stars'), '${stats.totalStars}', const Color(0xFFFFD700)),
      _StatTile(Icons.diamond_rounded, lang.t('جواهر', 'Gems'), '${stats.totalGems}', const Color(0xFF00E5FF)),
      _StatTile(Icons.auto_awesome_rounded, lang.t('ماس', 'Diamonds'), '${stats.totalDiamonds}', const Color(0xFFD500F9)),
      _StatTile(Icons.whatshot_rounded, lang.t('وضع الجنون', 'Fever Activations'), '${stats.totalFevers}', const Color(0xFFFF9100)),
      _StatTile(Icons.access_time_rounded, lang.t('وقت اللعب', 'Time Played'), _formatTime(stats.totalPlaySeconds), const Color(0xFF42A5F5)),
    ];

    return Directionality(
      textDirection: lang.direction,
      child: Scaffold(
        backgroundColor: theme.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: theme.accent),
          title: Text(
            lang.t('الإحصائيات', 'Statistics'),
            style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Center(child: LucyCharacter(mood: LucyMood.cheering, size: 90)),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tiles.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.4,
              ),
              itemBuilder: (_, i) {
                final t = tiles[i];
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [t.color.withValues(alpha: 0.18), t.color.withValues(alpha: 0.05)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: t.color.withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(t.icon, color: t.color, size: 22),
                      Text(
                        t.value,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 22,
                        ),
                      ),
                      Text(
                        t.label,
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  _StatTile(this.icon, this.label, this.value, this.color);
}
