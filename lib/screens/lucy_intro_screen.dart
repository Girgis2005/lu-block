import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/lang_service.dart';
import '../services/level_service.dart';
import '../widgets/lucy_character.dart';

class LucyIntroScreen extends StatefulWidget {
  final LangService lang;
  final LevelService levels;
  final VoidCallback onDone;

  const LucyIntroScreen({
    super.key,
    required this.lang,
    required this.levels,
    required this.onDone,
  });

  @override
  State<LucyIntroScreen> createState() => _LucyIntroScreenState();
}

class _LucyIntroScreenState extends State<LucyIntroScreen> {
  final PageController _ctrl = PageController();
  int _page = 0;

  late final List<_Slide> _slides = [
    _Slide(
      mood: LucyMood.happy,
      en: "Hi! I'm Lucy 👋\nA tiny cat with a big dream.",
      ar: "أهلاً! أنا لوسي 👋\nقطة صغيرة بحلم كبير.",
      bg: const Color(0xFFFF6B9D),
    ),
    _Slide(
      mood: LucyMood.worried,
      en: "My village got destroyed by a storm of falling blocks.",
      ar: "قريتي اتدمرت من عاصفة بلوكات ساقطة.",
      bg: const Color(0xFF7C4DFF),
    ),
    _Slide(
      mood: LucyMood.happy,
      en: "But you can help me rebuild it!\nClear blocks, collect ⭐ 💎 💠 — each one builds part of the village.",
      ar: "بس إنت تقدر تساعدني أبنيها!\nامسح بلوكات، اجمع ⭐ 💎 💠 — كل واحدة بتبني جزء من القرية.",
      bg: const Color(0xFF00BFA5),
    ),
    _Slide(
      mood: LucyMood.excited,
      en: "30 levels. A full village to rebuild.\nA grand tower at level 10. A boss at level 30.",
      ar: "30 ليفل. قرية كاملة محتاجة بناء.\nبرج كبير في الليفل 10. بوس نهائي في 30.",
      bg: const Color(0xFFFF9100),
    ),
    _Slide(
      mood: LucyMood.cheering,
      en: "Ready, hero?\nLet's begin our adventure!",
      ar: "جاهز يا بطل؟\nنبدأ مغامرتنا!",
      bg: const Color(0xFFD500F9),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    return Directionality(
      textDirection: lang.direction,
      child: Scaffold(
        backgroundColor: _slides[_page].bg,
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: TextButton(
                  onPressed: () async {
                    await widget.levels.markIntroSeen();
                    widget.onDone();
                  },
                  child: Text(
                    lang.t('تخطّي', 'Skip'),
                    style: GoogleFonts.poppins(color: Colors.white70),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _ctrl,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemCount: _slides.length,
                  itemBuilder: (_, i) {
                    final s = _slides[i];
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          LucyCharacter(mood: s.mood, size: 180),
                          const SizedBox(height: 32),
                          Text(
                            lang.isArabic ? s.ar : s.en,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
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
                children: List.generate(_slides.length, (i) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _page ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: i == _page ? 1 : 0.4),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    if (_page > 0)
                      OutlinedButton(
                        onPressed: () {
                          _ctrl.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white60),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        child: Text(lang.t('السابق', 'Back')),
                      ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () async {
                        if (_page < _slides.length - 1) {
                          _ctrl.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          );
                        } else {
                          await widget.levels.markIntroSeen();
                          widget.onDone();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: _slides[_page].bg,
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      child: Text(
                        _page < _slides.length - 1
                            ? lang.t('التالي', 'Next')
                            : lang.t('يلا نبدأ!', "Let's go!"),
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slide {
  final LucyMood mood;
  final String en;
  final String ar;
  final Color bg;

  _Slide({
    required this.mood,
    required this.en,
    required this.ar,
    required this.bg,
  });
}
