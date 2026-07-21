import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';
import '../services/lang_service.dart';
import '../services/theme_service.dart';

class ModeSelectorScreen extends StatelessWidget {
  final ThemeService themeService;
  final LangService langService;

  const ModeSelectorScreen({
    super.key,
    required this.themeService,
    required this.langService,
  });

  @override
  Widget build(BuildContext context) {
    final theme = themeService.current;
    final lang = langService;
    final modes = [GameMode.classic, GameMode.timeAttack, GameMode.starHunt];

    return Directionality(
      textDirection: lang.direction,
      child: Scaffold(
        backgroundColor: theme.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: theme.accent),
          title: Text(
            lang.t('اختر طور اللعب', 'Choose Mode'),
            style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: modes.map((m) => Expanded(child: _modeCard(context, m, theme, lang))).toList(),
          ),
        ),
      ),
    );
  }

  Widget _modeCard(BuildContext ctx, GameMode mode, GameTheme theme, LangService lang) {
    final iconMap = {
      GameMode.classic: Icons.grid_view_rounded,
      GameMode.timeAttack: Icons.timer_rounded,
      GameMode.starHunt: Icons.star_rounded,
    };
    final colorMap = {
      GameMode.classic: theme.accent,
      GameMode.timeAttack: const Color(0xFFFF1744),
      GameMode.starHunt: const Color(0xFFFFD700),
    };
    final color = colorMap[mode]!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.pop(ctx, mode),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withValues(alpha: 0.30), color.withValues(alpha: 0.10)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.20),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.20),
                  shape: BoxShape.circle,
                ),
                child: Icon(iconMap[mode], color: color, size: 36),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      lang.isArabic ? mode.labelAr() : mode.labelEn(),
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lang.isArabic ? mode.descAr() : mode.descEn(),
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: color, size: 32),
            ],
          ),
        ),
      ),
    );
  }
}
