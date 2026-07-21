import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/lang_service.dart';
import '../services/theme_service.dart';
import '../widgets/lucy_character.dart';

class TutorialScreen extends StatefulWidget {
  final ThemeService themeService;
  final LangService langService;
  final VoidCallback onDone;

  const TutorialScreen({
    super.key,
    required this.themeService,
    required this.langService,
    required this.onDone,
  });

  static Future<bool> hasSeen() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool('lu_block_tutorial_seen') ?? false;
  }

  static Future<void> markSeen() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('lu_block_tutorial_seen', true);
  }

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  final PageController _ctrl = PageController();
  int _page = 0;

  late final List<_Step> _steps = [
    _Step(
      icon: Icons.touch_app_rounded,
      ar: 'اسحب البلوك من تحت\nوحطّه على الشبكة',
      en: 'Drag a block from\nthe tray to the grid',
      color: const Color(0xFF00BFA5),
    ),
    _Step(
      icon: Icons.grid_view_rounded,
      ar: 'املأ صف أو عمود كامل\nبيتمسح وتاخد نقاط',
      en: 'Fill a row or column\nto clear it and score',
      color: const Color(0xFFFFD700),
    ),
    _Step(
      icon: Icons.local_fire_department_rounded,
      ar: '3 كومبو ورا بعض =\nوضع الجنون 🔥',
      en: '3 combos in a row =\nFever Mode 🔥',
      color: const Color(0xFFFF1744),
    ),
    _Step(
      icon: Icons.star_rounded,
      ar: 'اجمع ⭐ 💎 💠\nعشان تخلص الليفلات',
      en: 'Collect ⭐ 💎 💠\nto beat levels',
      color: const Color(0xFFD500F9),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = widget.themeService.current;
    final lang = widget.langService;
    final last = _page == _steps.length - 1;

    return Directionality(
      textDirection: lang.direction,
      child: Scaffold(
        backgroundColor: theme.background,
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: TextButton(
                  onPressed: () async {
                    await TutorialScreen.markSeen();
                    widget.onDone();
                  },
                  child: Text(
                    lang.t('تخطّي', 'Skip'),
                    style: GoogleFonts.poppins(color: Colors.white60),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _ctrl,
                  itemCount: _steps.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) {
                    final s = _steps[i];
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const LucyCharacter(mood: LucyMood.cheering, size: 110),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: s.color.withValues(alpha: 0.20),
                              shape: BoxShape.circle,
                              border: Border.all(color: s.color, width: 3),
                            ),
                            child: Icon(s.icon, color: s.color, size: 64),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            lang.isArabic ? s.ar : s.en,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_steps.length, (i) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _page ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: theme.accent.withValues(alpha: i == _page ? 1 : 0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ElevatedButton(
                  onPressed: () async {
                    if (last) {
                      await TutorialScreen.markSeen();
                      widget.onDone();
                    } else {
                      _ctrl.nextPage(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.accent,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: Text(
                    last ? lang.t('يلا نلعب!', "Let's Play!") : lang.t('التالي', 'Next'),
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step {
  final IconData icon;
  final String ar;
  final String en;
  final Color color;
  _Step({required this.icon, required this.ar, required this.en, required this.color});
}
