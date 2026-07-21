import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/level.dart';
import '../services/lang_service.dart';
import '../services/theme_service.dart';

class GoalsStrip extends StatelessWidget {
  final Level level;
  final int stars;
  final int gems;
  final int diamonds;
  final int lines;
  final int score;
  final GameTheme theme;
  final LangService lang;

  const GoalsStrip({
    super.key,
    required this.level,
    required this.stars,
    required this.gems,
    required this.diamonds,
    required this.lines,
    required this.score,
    required this.theme,
    required this.lang,
  });

  int _progressFor(LevelGoalType type) {
    switch (type) {
      case LevelGoalType.stars: return stars;
      case LevelGoalType.gems: return gems;
      case LevelGoalType.diamonds: return diamonds;
      case LevelGoalType.lines: return lines;
      case LevelGoalType.score: return score;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: theme.boardBg.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: theme.accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              lang.t('ليفل ${level.number}', 'Lvl ${level.number}'),
              style: GoogleFonts.poppins(
                color: theme.accent,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ...level.goals.map((g) {
            final progress = _progressFor(g.type);
            final remaining = (g.target - progress).clamp(0, g.target);
            final done = remaining == 0;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: done
                      ? const Color(0xFF00C853).withValues(alpha: 0.2)
                      : g.color().withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: done
                        ? const Color(0xFF00C853)
                        : g.color().withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      done ? Icons.check_circle_rounded : g.icon(),
                      color: done ? const Color(0xFF00C853) : g.color(),
                      size: 14,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      done ? '✓' : '$remaining',
                      style: GoogleFonts.poppins(
                        color: done ? const Color(0xFF00C853) : g.color(),
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
