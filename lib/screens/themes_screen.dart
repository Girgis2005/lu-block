import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/lang_service.dart';
import '../services/theme_service.dart';

class ThemesScreen extends StatefulWidget {
  final ThemeService themeService;
  final LangService langService;

  const ThemesScreen({super.key, required this.themeService, required this.langService});

  @override
  State<ThemesScreen> createState() => _ThemesScreenState();
}

class _ThemesScreenState extends State<ThemesScreen> {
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
            lang.t('اختر ثيم', 'Choose Theme'),
            style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
        body: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.95,
          ),
          itemCount: widget.themeService.all.length,
          itemBuilder: (ctx, i) {
            final t = widget.themeService.all[i];
            final isSelected = i == widget.themeService.index;
            return InkWell(
              onTap: () async {
                await widget.themeService.set(i);
                setState(() {});
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: BoxDecoration(
                  color: t.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? t.accent : Colors.transparent,
                    width: 3,
                  ),
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: t.boardBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.all(10),
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: 4,
                            crossAxisSpacing: 4,
                          ),
                          itemCount: 8,
                          itemBuilder: (_, idx) => Container(
                            decoration: BoxDecoration(
                              color: t.blockColors[idx % t.blockColors.length],
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      lang.isArabic ? t.nameAr : t.nameEn,
                      style: GoogleFonts.poppins(
                        color: t.isDark ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (isSelected)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Icon(Icons.check_circle, color: t.accent, size: 18),
                      ),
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
