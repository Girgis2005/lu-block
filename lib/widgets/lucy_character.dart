import 'package:flutter/material.dart';
import 'dart:math';

enum LucyMood { happy, excited, worried, cheering, sleeping }
enum AvatarType { lucy, luke, lulu, lord }

extension AvatarMeta on AvatarType {
  String labelEn() {
    switch (this) {
      case AvatarType.lucy: return 'Lucy';
      case AvatarType.luke: return 'Luke the Aviator';
      case AvatarType.lulu: return 'Lulu the Mage';
      case AvatarType.lord: return 'Lord Lucius';
    }
  }

  String labelAr() {
    switch (this) {
      case AvatarType.lucy: return 'لوسي';
      case AvatarType.luke: return 'لوك الطيّار';
      case AvatarType.lulu: return 'لولو الساحرة';
      case AvatarType.lord: return 'اللورد لوسيوس';
    }
  }

  int unlockLevel() {
    switch (this) {
      case AvatarType.lucy: return 1;
      case AvatarType.luke: return 5;
      case AvatarType.lulu: return 10;
      case AvatarType.lord: return 20;
    }
  }

  Color bodyColor() {
    switch (this) {
      case AvatarType.lucy: return const Color(0xFFFFA8C9);
      case AvatarType.luke: return const Color(0xFFFFCC80);
      case AvatarType.lulu: return const Color(0xFFCE93D8);
      case AvatarType.lord: return const Color(0xFFFFD54F);
    }
  }
}

class LucyCharacter extends StatefulWidget {
  final LucyMood mood;
  final double size;
  final String? speech;
  final AvatarType avatar;

  const LucyCharacter({
    super.key,
    this.mood = LucyMood.happy,
    this.size = 80,
    this.speech,
    this.avatar = AvatarType.lucy,
  });

  @override
  State<LucyCharacter> createState() => _LucyCharacterState();
}

class _LucyCharacterState extends State<LucyCharacter> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  static const double _bubbleSlot = 38;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size + _bubbleSlot,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: 0,
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, child) {
                final bounce = sin(_ctrl.value * pi) * 4;
                return Transform.translate(
                  offset: Offset(0, -bounce),
                  child: child,
                );
              },
              child: SizedBox(
                width: widget.size,
                height: widget.size,
                child: CustomPaint(
                  painter: _LucyPainter(mood: widget.mood, avatar: widget.avatar),
                ),
              ),
            ),
          ),
          if (widget.speech != null)
            Positioned(
              top: 0,
              child: AnimatedOpacity(
                opacity: 1.0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  constraints: BoxConstraints(maxWidth: widget.size * 1.8),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    widget.speech!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LucyPainter extends CustomPainter {
  final LucyMood mood;
  final AvatarType avatar;

  _LucyPainter({required this.mood, this.avatar = AvatarType.lucy});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h * 0.55;

    final base = avatar.bodyColor();
    final lighter = HSLColor.fromColor(base).withLightness(0.92).toColor();
    final darker = HSLColor.fromColor(base).withLightness(0.50).toColor();
    final radius = w * 0.40;

    final earOuter = Paint()..color = base;
    final leftEar = Path()
      ..moveTo(cx - radius * 0.55, cy - radius * 0.85)
      ..quadraticBezierTo(cx - radius * 0.95, cy - radius * 1.4, cx - radius * 0.75, cy - radius * 0.45)
      ..close();
    final rightEar = Path()
      ..moveTo(cx + radius * 0.55, cy - radius * 0.85)
      ..quadraticBezierTo(cx + radius * 0.95, cy - radius * 1.4, cx + radius * 0.75, cy - radius * 0.45)
      ..close();
    canvas.drawPath(leftEar, earOuter);
    canvas.drawPath(rightEar, earOuter);

    final earInner = Paint()..color = const Color(0xFFFFB3D9);
    final leftEarInner = Path()
      ..moveTo(cx - radius * 0.55, cy - radius * 0.85)
      ..quadraticBezierTo(cx - radius * 0.85, cy - radius * 1.20, cx - radius * 0.72, cy - radius * 0.55)
      ..close();
    final rightEarInner = Path()
      ..moveTo(cx + radius * 0.55, cy - radius * 0.85)
      ..quadraticBezierTo(cx + radius * 0.85, cy - radius * 1.20, cx + radius * 0.72, cy - radius * 0.55)
      ..close();
    canvas.drawPath(leftEarInner, earInner);
    canvas.drawPath(rightEarInner, earInner);

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + radius * 1.1), width: radius * 1.8, height: radius * 0.4),
      shadowPaint,
    );

    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.5),
        radius: 1.1,
        colors: [Colors.white, lighter, base, darker],
        stops: const [0.0, 0.18, 0.65, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: radius));

    canvas.drawCircle(Offset(cx, cy), radius, bodyPaint);

    final outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.014
      ..color = darker;
    canvas.drawCircle(Offset(cx, cy), radius, outlinePaint);

    final cheekPaint = Paint()
      ..color = const Color(0xFFFF4081).withValues(alpha: 0.50)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(Offset(cx - radius * 0.55, cy + radius * 0.20), radius * 0.16, cheekPaint);
    canvas.drawCircle(Offset(cx + radius * 0.55, cy + radius * 0.20), radius * 0.16, cheekPaint);

    _paintAccessories(canvas, w, h, cx, cy);

    final eyePaint = Paint()..color = const Color(0xFF1A1A2E);
    final eyeWhitePaint = Paint()..color = Colors.white;
    final eyeY = cy - w * 0.05;

    switch (mood) {
      case LucyMood.happy:
      case LucyMood.cheering:
        canvas.drawCircle(Offset(cx - w * 0.14, eyeY), w * 0.10, eyeWhitePaint);
        canvas.drawCircle(Offset(cx + w * 0.14, eyeY), w * 0.10, eyeWhitePaint);
        canvas.drawCircle(Offset(cx - w * 0.13, eyeY + w * 0.005), w * 0.07, eyePaint);
        canvas.drawCircle(Offset(cx + w * 0.15, eyeY + w * 0.005), w * 0.07, eyePaint);
        canvas.drawCircle(Offset(cx - w * 0.110, eyeY - w * 0.025), w * 0.030, eyeWhitePaint);
        canvas.drawCircle(Offset(cx + w * 0.170, eyeY - w * 0.025), w * 0.030, eyeWhitePaint);
        canvas.drawCircle(Offset(cx - w * 0.140, eyeY + w * 0.030), w * 0.014, eyeWhitePaint);
        canvas.drawCircle(Offset(cx + w * 0.140, eyeY + w * 0.030), w * 0.014, eyeWhitePaint);
        break;
      case LucyMood.excited:
        _drawSparkleEye(canvas, Offset(cx - w * 0.14, eyeY), w * 0.07);
        _drawSparkleEye(canvas, Offset(cx + w * 0.14, eyeY), w * 0.07);
        break;
      case LucyMood.worried:
        canvas.drawArc(
          Rect.fromCircle(center: Offset(cx - w * 0.14, eyeY), radius: w * 0.07),
          pi, pi, false,
          Paint()..color = const Color(0xFF1A1A2E)..style = PaintingStyle.stroke..strokeWidth = 3,
        );
        canvas.drawArc(
          Rect.fromCircle(center: Offset(cx + w * 0.14, eyeY), radius: w * 0.07),
          pi, pi, false,
          Paint()..color = const Color(0xFF1A1A2E)..style = PaintingStyle.stroke..strokeWidth = 3,
        );
        break;
      case LucyMood.sleeping:
        final zPaint = Paint()..color = Colors.black87..style = PaintingStyle.stroke..strokeWidth = 2.5;
        canvas.drawLine(Offset(cx - w * 0.20, eyeY), Offset(cx - w * 0.08, eyeY), zPaint);
        canvas.drawLine(Offset(cx + w * 0.08, eyeY), Offset(cx + w * 0.20, eyeY), zPaint);
        break;
    }

    final mouthY = cy + w * 0.10;
    final mouthPaint = Paint()
      ..color = const Color(0xFF1A1A2E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    if (mood == LucyMood.cheering || mood == LucyMood.excited) {
      final mouthPath = Path()
        ..moveTo(cx - w * 0.10, mouthY)
        ..quadraticBezierTo(cx, mouthY + w * 0.12, cx + w * 0.10, mouthY);
      final mouthFill = Paint()..color = const Color(0xFFD32F2F);
      canvas.drawPath(
        Path()..addPath(mouthPath, Offset.zero)..close(),
        mouthFill,
      );
      canvas.drawPath(mouthPath, mouthPaint);
      final tonguePaint = Paint()..color = const Color(0xFFFF80AB);
      canvas.drawCircle(Offset(cx, mouthY + w * 0.06), w * 0.035, tonguePaint);
    } else if (mood == LucyMood.worried) {
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, mouthY + w * 0.05), width: w * 0.18, height: w * 0.10),
        pi, pi, false, mouthPaint,
      );
    } else {
      final mouthPath = Path()
        ..moveTo(cx - w * 0.07, mouthY)
        ..quadraticBezierTo(cx, mouthY + w * 0.05, cx + w * 0.07, mouthY);
      canvas.drawPath(mouthPath, mouthPaint);
    }
  }

  void _drawSparkleEye(Canvas canvas, Offset c, double r) {
    final star = Path();
    for (var i = 0; i < 5; i++) {
      final angle = -pi / 2 + i * 2 * pi / 5;
      final outer = Offset(c.dx + cos(angle) * r, c.dy + sin(angle) * r);
      final inner = Offset(
        c.dx + cos(angle + pi / 5) * r * 0.45,
        c.dy + sin(angle + pi / 5) * r * 0.45,
      );
      if (i == 0) star.moveTo(outer.dx, outer.dy);
      star.lineTo(outer.dx, outer.dy);
      star.lineTo(inner.dx, inner.dy);
    }
    star.close();
    canvas.drawPath(
      star,
      Paint()
        ..color = const Color(0xFFFFD700)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1),
    );
    canvas.drawPath(star, Paint()..color = const Color(0xFFFFEA00));
  }

  void _paintAccessories(Canvas canvas, double w, double h, double cx, double cy) {
    switch (avatar) {
      case AvatarType.lucy:
        return;
      case AvatarType.luke:
        final goggles = Paint()
          ..color = const Color(0xFF5D4037)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.04;
        canvas.drawCircle(Offset(cx - w * 0.14, cy - w * 0.05), w * 0.11, goggles);
        canvas.drawCircle(Offset(cx + w * 0.14, cy - w * 0.05), w * 0.11, goggles);
        return;
      case AvatarType.lulu:
        final hatPath = Path()
          ..moveTo(cx, cy - w * 0.55)
          ..lineTo(cx - w * 0.32, cy - w * 0.20)
          ..lineTo(cx + w * 0.32, cy - w * 0.20)
          ..close();
        canvas.drawPath(hatPath, Paint()..color = const Color(0xFF311B92));
        canvas.drawCircle(
          Offset(cx, cy - w * 0.52),
          w * 0.04,
          Paint()..color = const Color(0xFFFFEA00),
        );
        return;
      case AvatarType.lord:
        final crown = Path()
          ..moveTo(cx - w * 0.28, cy - w * 0.27)
          ..lineTo(cx - w * 0.28, cy - w * 0.45)
          ..lineTo(cx - w * 0.14, cy - w * 0.35)
          ..lineTo(cx, cy - w * 0.50)
          ..lineTo(cx + w * 0.14, cy - w * 0.35)
          ..lineTo(cx + w * 0.28, cy - w * 0.45)
          ..lineTo(cx + w * 0.28, cy - w * 0.27)
          ..close();
        canvas.drawPath(crown, Paint()..color = const Color(0xFFFFC107));
        canvas.drawPath(
          crown,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = const Color(0xFF8D6E00),
        );
        canvas.drawCircle(Offset(cx, cy - w * 0.40), w * 0.025, Paint()..color = const Color(0xFFE91E63));
        return;
    }
  }

  @override
  bool shouldRepaint(covariant _LucyPainter old) => old.mood != mood || old.avatar != avatar;
}
