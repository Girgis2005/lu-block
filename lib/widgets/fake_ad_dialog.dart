import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/ads_service.dart';
import '../services/lang_service.dart';

Future<bool> showFakeRewardedAd(
  BuildContext context, {
  required AdReward reward,
  required LangService lang,
  Duration totalDuration = const Duration(seconds: 4),
}) async {
  final completer = Completer<bool>();
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black87,
    builder: (ctx) => _FakeAdDialog(
      reward: reward,
      lang: lang,
      totalDuration: totalDuration,
      onDone: (claimed) {
        Navigator.of(ctx).pop();
        if (!completer.isCompleted) completer.complete(claimed);
      },
    ),
  );
  return completer.future;
}

class _FakeAdDialog extends StatefulWidget {
  final AdReward reward;
  final LangService lang;
  final Duration totalDuration;
  final void Function(bool claimed) onDone;

  const _FakeAdDialog({
    required this.reward,
    required this.lang,
    required this.totalDuration,
    required this.onDone,
  });

  @override
  State<_FakeAdDialog> createState() => _FakeAdDialogState();
}

class _FakeAdDialogState extends State<_FakeAdDialog> with TickerProviderStateMixin {
  late AnimationController _ctrl;
  late AnimationController _logoCtrl;
  Timer? _timer;
  int _remaining = 0;
  bool _canSkip = false;

  @override
  void initState() {
    super.initState();
    _remaining = widget.totalDuration.inSeconds;
    _ctrl = AnimationController(vsync: this, duration: widget.totalDuration);
    _logoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _ctrl.forward();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _remaining--;
        if (_remaining <= 0) {
          _canSkip = true;
          _timer?.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _logoCtrl.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    return Material(
      color: Colors.black,
      child: SafeArea(
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _logoCtrl,
              builder: (_, __) => Container(
                decoration: BoxDecoration(
                  gradient: SweepGradient(
                    colors: const [
                      Color(0xFF6A11CB),
                      Color(0xFF2575FC),
                      Color(0xFF6A11CB),
                    ],
                    transform: GradientRotation(_logoCtrl.value * 6.28),
                  ),
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    lang.t('إعلان تجريبي', 'Demo Ad'),
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                      fontSize: 14,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AnimatedBuilder(
                    animation: _logoCtrl,
                    builder: (_, __) {
                      final scale = 1.0 + 0.05 * sin(_logoCtrl.value * 6.28);
                      return Transform.scale(
                        scale: scale,
                        child: ShaderMask(
                          shaderCallback: (rect) => const LinearGradient(
                            colors: [Colors.white, Color(0xFFFFD700)],
                          ).createShader(rect),
                          child: Text(
                            'LU BLOCK',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 60,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 6,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    lang.t('شاهد لتكسب: ', 'Watch to earn: ') +
                        (lang.isArabic ? widget.reward.labelAr() : widget.reward.labelEn()),
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  AnimatedBuilder(
                    animation: _ctrl,
                    builder: (_, __) => SizedBox(
                      width: 220,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: _ctrl.value,
                          minHeight: 6,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation(Color(0xFFFFD700)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${lang.t("تخطّي خلال", "Skip in")} ${_remaining}s',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEB3B),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'AD',
                  style: GoogleFonts.poppins(
                    color: Colors.black,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            if (_canSkip)
              Positioned(
                bottom: 32,
                left: 0,
                right: 0,
                child: Center(
                  child: ElevatedButton.icon(
                    onPressed: () => widget.onDone(true),
                    icon: const Icon(Icons.check_circle_rounded),
                    label: Text(
                      lang.t('احصل على المكافأة', 'Claim Reward'),
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00C853),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class FakeBannerAd extends StatefulWidget {
  const FakeBannerAd({super.key});

  @override
  State<FakeBannerAd> createState() => _FakeBannerAdState();
}

class _FakeBannerAdState extends State<FakeBannerAd> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  int _index = 0;
  Timer? _rotateTimer;

  static const _slides = [
    ('Try our other game!', '🎮 Star Quest', Color(0xFF7C4DFF)),
    ('Get Lu Block PRO!', '✨ Remove ads', Color(0xFFFF4081)),
    ('Watch & earn 50 coins', '💰 Tap to start', Color(0xFFFFC107)),
    ('Beat your high score!', '🔥 New Daily Mission', Color(0xFF00BCD4)),
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _ctrl.forward();
    _rotateTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      _ctrl.reverse().then((_) {
        if (!mounted) return;
        setState(() => _index = (_index + 1) % _slides.length);
        _ctrl.forward();
      });
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _rotateTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_index];
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        border: Border(top: BorderSide(color: slide.$3.withValues(alpha: 0.6), width: 2)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEB3B),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Text(
              'AD',
              style: GoogleFonts.poppins(
                color: Colors.black,
                fontSize: 10,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) => Opacity(
                opacity: _ctrl.value,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slide.$2,
                      style: GoogleFonts.poppins(
                        color: slide.$3,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      slide.$1,
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: slide.$3,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'INSTALL',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
