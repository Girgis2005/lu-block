import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/lang_service.dart';
import '../services/streak_service.dart';
import '../services/theme_service.dart';
import '../widgets/lucy_character.dart';

class StreakScreen extends StatefulWidget {
  final ThemeService themeService;
  final LangService langService;
  final StreakService streakService;

  const StreakScreen({
    super.key,
    required this.themeService,
    required this.langService,
    required this.streakService,
  });

  @override
  State<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends State<StreakScreen> {
  @override
  void initState() {
    super.initState();
    widget.streakService.addListener(_onChange);
  }

  @override
  void dispose() {
    widget.streakService.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  Future<void> _claim(int day) async {
    final reward = await widget.streakService.claimDay(day);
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
    final svc = widget.streakService;

    return Directionality(
      textDirection: lang.direction,
      child: Scaffold(
        backgroundColor: theme.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: theme.accent),
          title: Text(
            lang.t('سلسلة الدخول اليومي', 'Daily Streak'),
            style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: LucyCharacter(
                mood: LucyMood.cheering,
                size: 90,
                speech: lang.t('${svc.streak} يوم متواصل!', '${svc.streak}-day streak!'),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF1744), Color(0xFFFF9100)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 22),
                    const SizedBox(width: 6),
                    Text(
                      lang.t('${svc.streak} يوم', '${svc.streak} days'),
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 7,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.95,
              ),
              itemBuilder: (_, day) {
                final unlocked = day < svc.streak;
                final claimed = svc.claimed[day];
                return GestureDetector(
                  onTap: unlocked && !claimed ? () => _claim(day) : null,
                  child: Container(
                    decoration: BoxDecoration(
                      color: claimed
                          ? const Color(0xFF00C853).withValues(alpha: 0.18)
                          : unlocked
                              ? theme.accent.withValues(alpha: 0.18)
                              : theme.boardBg.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: claimed
                            ? const Color(0xFF00C853)
                            : unlocked
                                ? theme.accent
                                : Colors.white12,
                        width: 2,
                      ),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          lang.t('يوم ${day + 1}', 'Day ${day + 1}'),
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Icon(
                          claimed
                              ? Icons.check_circle_rounded
                              : Icons.monetization_on_rounded,
                          color: claimed
                              ? const Color(0xFF00C853)
                              : const Color(0xFFFFD700),
                          size: 28,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '+${svc.rewardForDay(day)}',
                          style: GoogleFonts.poppins(
                            color: claimed
                                ? const Color(0xFF00C853)
                                : const Color(0xFFFFD700),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.boardBg.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                lang.t(
                  'العب كل يوم عشان تكمّل السلسلة. لو فاتك يوم، تبدأ من الأول.',
                  "Play every day to keep your streak. Miss a day and you'll restart.",
                ),
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
