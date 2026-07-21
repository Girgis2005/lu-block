import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/ads_service.dart';
import '../services/lang_service.dart';
import '../services/missions_service.dart';
import '../services/storage_service.dart';
import '../services/theme_service.dart';

class MissionsScreen extends StatefulWidget {
  final MissionsService missionsService;
  final ThemeService themeService;
  final LangService langService;
  final StorageService storage;
  final AdsService adsService;

  const MissionsScreen({
    super.key,
    required this.missionsService,
    required this.themeService,
    required this.langService,
    required this.storage,
    required this.adsService,
  });

  @override
  State<MissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends State<MissionsScreen> {
  Future<void> _claim() async {
    final earned = await widget.missionsService.claimAll();
    if (earned > 0) {
      final coins = await widget.storage.getCoins();
      await widget.storage.setCoins(coins + earned);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('+$earned coins!')),
      );
      setState(() {});
    }
  }

  Future<void> _doubleViaAd(Mission m) async {
    final ok = await widget.adsService.showRewardedAd(AdReward.doubleCoins);
    if (!ok) return;
    final coins = await widget.storage.getCoins();
    await widget.storage.setCoins(coins + m.reward);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('+${m.reward} bonus coins!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.themeService.current;
    final lang = widget.langService;
    final missions = widget.missionsService.missions;
    final hasClaimable = missions.any((m) => m.done && !m.claimed);

    return Directionality(
      textDirection: lang.direction,
      child: Scaffold(
        backgroundColor: theme.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: theme.accent),
          title: Text(
            lang.t('المهام اليومية', 'Daily Missions'),
            style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: missions.length,
          itemBuilder: (ctx, i) {
            final m = missions[i];
            final progress = (m.progress / m.target).clamp(0.0, 1.0);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.boardBg.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: theme.accent.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: theme.accent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(m.icon(), color: theme.accent, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lang.isArabic ? m.labelAr() : m.labelEn(),
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${m.progress}/${m.target}',
                              style: GoogleFonts.poppins(
                                color: Colors.white60,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.monetization_on, color: Color(0xFFFFD700), size: 16),
                            const SizedBox(width: 4),
                            Text('${m.reward}',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFFFFD700),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                )),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: theme.emptyCell,
                      valueColor: AlwaysStoppedAnimation(theme.accent),
                    ),
                  ),
                  if (m.claimed)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(children: [
                        const Icon(Icons.check_circle, color: Colors.green, size: 18),
                        const SizedBox(width: 6),
                        Text(lang.t('تم التحصيل', 'Claimed'),
                            style: GoogleFonts.poppins(color: Colors.green, fontWeight: FontWeight.w600)),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () => _doubleViaAd(m),
                          icon: const Icon(Icons.movie_filter_rounded, color: Color(0xFF00C853)),
                          label: Text(lang.t('ضاعف بالإعلان', 'Double via Ad'),
                              style: GoogleFonts.poppins(color: const Color(0xFF00C853))),
                        ),
                      ]),
                    )
                  else if (m.done)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(lang.t('جاهزة للتحصيل', 'Ready to claim'),
                          style: GoogleFonts.poppins(color: theme.accent, fontWeight: FontWeight.w600)),
                    ),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: hasClaimable
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: _claim,
                  icon: const Icon(Icons.card_giftcard_rounded),
                  label: Text(lang.t('تحصيل المكافآت', 'Claim Rewards')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.accent,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}
