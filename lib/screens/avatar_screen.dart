import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/avatar_service.dart';
import '../services/lang_service.dart';
import '../services/level_service.dart';
import '../services/theme_service.dart';
import '../widgets/lucy_character.dart';

class AvatarScreen extends StatefulWidget {
  final AvatarService avatarService;
  final LevelService levelService;
  final ThemeService themeService;
  final LangService langService;

  const AvatarScreen({
    super.key,
    required this.avatarService,
    required this.levelService,
    required this.themeService,
    required this.langService,
  });

  @override
  State<AvatarScreen> createState() => _AvatarScreenState();
}

class _AvatarScreenState extends State<AvatarScreen> {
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
            lang.t('اختر شخصيتك', 'Choose Avatar'),
            style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
        body: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemCount: AvatarType.values.length,
          itemBuilder: (_, i) {
            final a = AvatarType.values[i];
            final unlocked = widget.avatarService.isUnlocked(a, widget.levelService.highestUnlocked);
            final selected = widget.avatarService.selected == a;
            return GestureDetector(
              onTap: unlocked
                  ? () async {
                      await widget.avatarService.select(a);
                      setState(() {});
                    }
                  : null,
              child: Container(
                decoration: BoxDecoration(
                  color: theme.boardBg.withValues(alpha: unlocked ? 0.6 : 0.3),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected ? theme.accent : Colors.transparent,
                    width: 3,
                  ),
                ),
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Opacity(
                      opacity: unlocked ? 1 : 0.3,
                      child: LucyCharacter(
                        avatar: a,
                        mood: LucyMood.cheering,
                        size: 90,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      lang.isArabic ? a.labelAr() : a.labelEn(),
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    if (!unlocked) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.lock_rounded, color: Colors.white54, size: 12),
                            const SizedBox(width: 4),
                            Text(
                              lang.t('ليفل ${a.unlockLevel()}', 'Level ${a.unlockLevel()}'),
                              style: GoogleFonts.poppins(
                                color: Colors.white54,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else if (selected) ...[
                      const SizedBox(height: 4),
                      Icon(Icons.check_circle, color: theme.accent, size: 18),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
