import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/achievements_service.dart';
import '../services/lang_service.dart';
import '../services/theme_service.dart';

class AchievementsScreen extends StatefulWidget {
  final AchievementsService achievements;
  final ThemeService themeService;
  final LangService langService;

  const AchievementsScreen({
    super.key,
    required this.achievements,
    required this.themeService,
    required this.langService,
  });

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  @override
  void initState() {
    super.initState();
    widget.achievements.addListener(_onChange);
  }

  @override
  void dispose() {
    widget.achievements.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  Future<void> _claim(String id) async {
    final reward = await widget.achievements.claim(id);
    if (reward > 0 && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('+$reward coins!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.themeService.current;
    final lang = widget.langService;
    final list = AchievementsService.all;
    final completedCount = list.where((a) => widget.achievements.isDone(a)).length;

    return Directionality(
      textDirection: lang.direction,
      child: Scaffold(
        backgroundColor: theme.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: theme.accent),
          title: Text(
            lang.t('الإنجازات', 'Achievements'),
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
                    '$completedCount/${list.length}',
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
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (_, i) {
            final a = list[i];
            final progress = widget.achievements.statFor(a.type);
            final pct = (progress / a.target).clamp(0.0, 1.0);
            final done = widget.achievements.isDone(a);
            final claimed = widget.achievements.isClaimed(a.id);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.boardBg.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: claimed
                      ? const Color(0xFF00C853)
                      : done
                          ? a.color()
                          : Colors.white12,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: a.color().withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(a.icon(), color: a.color(), size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang.isArabic ? a.nameAr : a.nameEn,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$progress/${a.target}',
                          style: GoogleFonts.poppins(
                            color: Colors.white60,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: pct,
                            minHeight: 5,
                            backgroundColor: theme.emptyCell,
                            valueColor: AlwaysStoppedAnimation(a.color()),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (claimed)
                    const Icon(Icons.check_circle, color: Color(0xFF00C853))
                  else if (done)
                    GestureDetector(
                      onTap: () => _claim(a.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.monetization_on, color: Colors.black87, size: 14),
                            const SizedBox(width: 3),
                            Text(
                              '${a.reward}',
                              style: GoogleFonts.poppins(
                                color: Colors.black87,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '+${a.reward}',
                        style: GoogleFonts.poppins(
                          color: Colors.white54,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
