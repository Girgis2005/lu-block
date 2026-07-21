import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/lang_service.dart';
import '../services/storage_service.dart';
import '../services/theme_service.dart';

Future<int> showTreasureChest(
  BuildContext context, {
  required GameTheme theme,
  required LangService lang,
  required StorageService storage,
}) async {
  final rng = Random();
  final reward = [50, 75, 100, 150, 200, 300, 500][rng.nextInt(7)];
  final coins = await storage.getCoins();
  await storage.setCoins(coins + reward);

  if (!context.mounted) return reward;
  await showDialog<void>(
    context: context,
    builder: (ctx) => _ChestDialog(reward: reward, theme: theme, lang: lang),
  );
  return reward;
}

class _ChestDialog extends StatefulWidget {
  final int reward;
  final GameTheme theme;
  final LangService lang;

  const _ChestDialog({required this.reward, required this.theme, required this.lang});

  @override
  State<_ChestDialog> createState() => _ChestDialogState();
}

class _ChestDialogState extends State<_ChestDialog> with TickerProviderStateMixin {
  late AnimationController _shake;
  late AnimationController _open;
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..repeat(reverse: true);
    _open = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _shake.dispose();
    _open.dispose();
    super.dispose();
  }

  void _openChest() {
    setState(() => _opened = true);
    _shake.stop();
    _open.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: widget.theme.boardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.lang.t('🎁 صندوق كنز!', '🎁 Treasure Chest!'),
              style: GoogleFonts.poppins(
                color: const Color(0xFFFFD700),
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: AnimatedBuilder(
                animation: Listenable.merge([_shake, _open]),
                builder: (_, __) {
                  final shakeOffset = !_opened
                      ? sin(_shake.value * pi * 6) * 4
                      : 0.0;
                  return Transform.translate(
                    offset: Offset(shakeOffset, 0),
                    child: CustomPaint(
                      size: const Size(140, 120),
                      painter: _ChestPainter(openProgress: _open.value),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            if (_opened) ...[
              ScaleTransition(
                scale: CurvedAnimation(parent: _open, curve: const Interval(0.5, 1, curve: Curves.elasticOut)),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.monetization_on, color: Colors.white, size: 28),
                      const SizedBox(width: 6),
                      Text(
                        '+${widget.reward}',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 28,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.theme.accent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 46),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(widget.lang.t('شكراً', 'Awesome!')),
              ),
            ] else
              ElevatedButton.icon(
                onPressed: _openChest,
                icon: const Icon(Icons.touch_app),
                label: Text(widget.lang.t('افتح الصندوق', 'Open Chest')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD700),
                  foregroundColor: Colors.black87,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChestPainter extends CustomPainter {
  final double openProgress;
  _ChestPainter({required this.openProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final body = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFA0522D), Color(0xFF6E3D1A)],
      ).createShader(Rect.fromLTWH(0, h * 0.4, w, h * 0.6));

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.1, h * 0.4, w * 0.8, h * 0.55),
        const Radius.circular(8),
      ),
      body,
    );

    final goldBand = Paint()..color = const Color(0xFFFFC107);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.1, h * 0.55, w * 0.8, h * 0.05),
      goldBand,
    );

    final lockPaint = Paint()..color = const Color(0xFFFFD700);
    canvas.drawCircle(Offset(w / 2, h * 0.6), w * 0.05, lockPaint);

    final lidAngle = openProgress * -1.2;
    canvas.save();
    canvas.translate(w / 2, h * 0.4);
    canvas.rotate(lidAngle);
    canvas.translate(-w / 2, -h * 0.4);

    final lid = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFC68642), Color(0xFFA0522D)],
      ).createShader(Rect.fromLTWH(0, 0, w, h * 0.4));

    final lidPath = Path()
      ..moveTo(w * 0.1, h * 0.4)
      ..lineTo(w * 0.1, h * 0.25)
      ..quadraticBezierTo(w * 0.5, h * 0.05, w * 0.9, h * 0.25)
      ..lineTo(w * 0.9, h * 0.4)
      ..close();
    canvas.drawPath(lidPath, lid);
    canvas.drawPath(
      lidPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFF6E3D1A),
    );
    canvas.restore();

    if (openProgress > 0.3) {
      final glow = Paint()
        ..color = const Color(0xFFFFD700).withValues(alpha: openProgress * 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
      canvas.drawCircle(Offset(w / 2, h * 0.45), w * 0.3 * openProgress, glow);
    }
  }

  @override
  bool shouldRepaint(covariant _ChestPainter old) => old.openProgress != openProgress;
}
