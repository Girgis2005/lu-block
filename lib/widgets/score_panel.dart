import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';
import '../services/lang_service.dart';
import '../services/theme_service.dart';

class ScorePanel extends StatelessWidget {
  final int score;
  final int highScore;
  final int coins;
  final int combo;
  final bool isFever;
  final GameTheme theme;
  final LangService lang;
  final VoidCallback onPause;
  final GameMode mode;
  final int? timeLeftMs;
  final int stars;
  final int gems;
  final int starGoal;

  const ScorePanel({
    super.key,
    required this.score,
    required this.highScore,
    required this.coins,
    required this.combo,
    required this.isFever,
    required this.theme,
    required this.lang,
    required this.onPause,
    this.mode = GameMode.classic,
    this.timeLeftMs,
    this.stars = 0,
    this.gems = 0,
    this.starGoal = 20,
  });

  @override
  Widget build(BuildContext context) {
    final txtColor = theme.isDark ? Colors.white : Colors.black87;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.boardBg.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                onPressed: onPause,
                icon: Icon(Icons.pause_circle_filled, color: theme.accent, size: 28),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '$score',
                      style: GoogleFonts.poppins(
                        color: txtColor,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${lang.t("أعلى:", "Best:")} $highScore',
                      style: GoogleFonts.poppins(
                        color: txtColor.withValues(alpha: 0.6),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (isFever)
                _badge(
                  gradient: const LinearGradient(colors: [Color(0xFFFF1744), Color(0xFFFF9100)]),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 16),
                      const SizedBox(width: 3),
                      Text(
                        lang.t('جنون!', 'FEVER!'),
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )
              else if (combo > 1)
                _badge(
                  color: theme.accent.withValues(alpha: 0.2),
                  border: theme.accent,
                  child: Text(
                    'x$combo',
                    style: GoogleFonts.poppins(
                      color: theme.accent,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              const SizedBox(width: 6),
              _badge(
                color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                border: const Color(0xFFFFD700).withValues(alpha: 0.4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on, color: Color(0xFFFFD700), size: 16),
                    const SizedBox(width: 3),
                    Text(
                      '$coins',
                      style: GoogleFonts.poppins(
                        color: const Color(0xFFFFD700),
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildSecondRow(),
        ],
      ),
    );
  }

  Widget _buildSecondRow() {
    final showTimer = mode == GameMode.timeAttack && timeLeftMs != null;
    final showStarGoal = mode == GameMode.starHunt;

    return Row(
      children: [
        if (showTimer)
          Expanded(
            child: _timerWidget(),
          )
        else if (showStarGoal)
          Expanded(
            child: _goalWidget(),
          )
        else
          Expanded(child: _modeChip()),
        const SizedBox(width: 8),
        _smallStat(
          icon: Icons.star_rounded,
          color: const Color(0xFFFFD700),
          label: '$stars',
        ),
        const SizedBox(width: 6),
        _smallStat(
          icon: Icons.diamond_rounded,
          color: const Color(0xFF00E5FF),
          label: '$gems',
        ),
      ],
    );
  }

  Widget _timerWidget() {
    final ms = timeLeftMs ?? 0;
    final seconds = (ms / 1000).ceil();
    final critical = seconds <= 10;
    final color = critical ? const Color(0xFFFF1744) : theme.accent;
    final progress = (ms / 90000).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.timer_rounded, color: color, size: 16),
          const SizedBox(width: 4),
          Text(
            '${seconds}s',
            style: GoogleFonts.poppins(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor: color.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _goalWidget() {
    final progress = (stars / starGoal).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD700).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, color: Color(0xFFFFD700), size: 16),
          const SizedBox(width: 4),
          Text(
            '$stars / $starGoal',
            style: GoogleFonts.poppins(
              color: const Color(0xFFFFD700),
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor: Colors.white12,
                valueColor: const AlwaysStoppedAnimation(Color(0xFFFFD700)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.style_rounded, color: theme.accent, size: 14),
          const SizedBox(width: 4),
          Text(
            lang.isArabic ? mode.labelAr() : mode.labelEn(),
            style: GoogleFonts.poppins(
              color: theme.accent,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallStat({required IconData icon, required Color color, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 3),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge({Gradient? gradient, Color? color, Color? border, required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: gradient == null ? color : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        border: border != null ? Border.all(color: border) : null,
      ),
      child: child,
    );
  }
}
