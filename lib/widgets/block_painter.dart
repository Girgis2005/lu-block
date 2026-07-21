import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/constants.dart';

class BlockPainter {
  static void paintBlock(
    Canvas canvas,
    Rect rect,
    Color color, {
    PowerType power = PowerType.none,
    double scale = 1.0,
    double glow = 0.0,
  }) {
    final innerRect = Rect.fromCenter(
      center: rect.center,
      width: rect.width * scale,
      height: rect.height * scale,
    );

    final radius = Radius.circular(rect.width * 0.20);
    final rrect = RRect.fromRectAndRadius(innerRect, radius);

    if (glow > 0) {
      final glowPaint = Paint()
        ..color = color.withValues(alpha: glow * 0.7)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 14 * glow);
      canvas.drawRRect(rrect, glowPaint);
    }

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.30)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawRRect(rrect.shift(const Offset(0, 2)), shadowPaint);

    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        BlockColors.shade(color, 1.30),
        color,
        BlockColors.shade(color, 0.72),
      ],
      stops: const [0.0, 0.5, 1.0],
    );

    final paint = Paint()..shader = gradient.createShader(innerRect);
    canvas.drawRRect(rrect, paint);

    final innerInset = innerRect.deflate(innerRect.width * 0.10);
    final innerRRect = RRect.fromRectAndRadius(innerInset, Radius.circular(innerInset.width * 0.16));
    final innerStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = innerRect.width * 0.025
      ..color = Colors.white.withValues(alpha: 0.18);
    canvas.drawRRect(innerRRect, innerStroke);

    final hi = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(
          innerRect.left + innerRect.width * 0.10,
          innerRect.top + innerRect.height * 0.10,
          innerRect.width * 0.50,
          innerRect.height * 0.18,
        ),
        Radius.circular(innerRect.width * 0.10),
      ));
    canvas.drawPath(hi, Paint()..color = Colors.white.withValues(alpha: 0.4));

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = BlockColors.shade(color, 0.55);
    canvas.drawRRect(rrect, borderPaint);

    if (power != PowerType.none) {
      _paintPowerIcon(canvas, innerRect, power);
    }
  }

  static void _paintPowerIcon(Canvas canvas, Rect rect, PowerType power) {
    final center = rect.center;
    final size = rect.width * 0.5;
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    switch (power) {
      case PowerType.star:
        final starPath = _starPath(center, size * 0.5, 5);
        canvas.drawPath(
          starPath,
          Paint()..color = const Color(0xFFFFD700)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
        );
        canvas.drawPath(starPath, Paint()..color = const Color(0xFFFFEA00));
        canvas.drawPath(
          starPath,
          Paint()
            ..color = const Color(0xFFFF8F00)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
        return;
      case PowerType.gem:
        final gemPath = Path()
          ..moveTo(center.dx, center.dy - size * 0.45)
          ..lineTo(center.dx + size * 0.40, center.dy - size * 0.10)
          ..lineTo(center.dx + size * 0.25, center.dy + size * 0.45)
          ..lineTo(center.dx - size * 0.25, center.dy + size * 0.45)
          ..lineTo(center.dx - size * 0.40, center.dy - size * 0.10)
          ..close();
        canvas.drawPath(
          gemPath,
          Paint()..color = const Color(0xFF00E5FF)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        );
        canvas.drawPath(gemPath, Paint()..color = const Color(0xFF00B8D4));
        canvas.drawLine(
          Offset(center.dx, center.dy - size * 0.45),
          Offset(center.dx, center.dy + size * 0.45),
          Paint()..color = Colors.white.withValues(alpha: 0.6)..strokeWidth = 1.5,
        );
        return;
      case PowerType.diamond:
        final diaPath = Path()
          ..moveTo(center.dx, center.dy - size * 0.50)
          ..lineTo(center.dx + size * 0.45, center.dy)
          ..lineTo(center.dx, center.dy + size * 0.50)
          ..lineTo(center.dx - size * 0.45, center.dy)
          ..close();
        canvas.drawPath(
          diaPath,
          Paint()..color = const Color(0xFFD500F9)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
        canvas.drawPath(diaPath, Paint()..color = const Color(0xFFE040FB));
        final highlightDia = Path()
          ..moveTo(center.dx, center.dy - size * 0.40)
          ..lineTo(center.dx + size * 0.18, center.dy - size * 0.08)
          ..lineTo(center.dx, center.dy)
          ..lineTo(center.dx - size * 0.18, center.dy - size * 0.08)
          ..close();
        canvas.drawPath(
          highlightDia,
          Paint()..color = Colors.white.withValues(alpha: 0.55),
        );
        return;
      case PowerType.bomb:
        canvas.drawCircle(center, size * 0.45, paint);
        final fusePaint = Paint()
          ..color = const Color(0xFFFFB300)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        canvas.drawLine(
          Offset(center.dx + size * 0.3, center.dy - size * 0.4),
          Offset(center.dx + size * 0.5, center.dy - size * 0.7),
          fusePaint,
        );
        break;
      case PowerType.lightning:
        final path = Path()
          ..moveTo(center.dx - size * 0.25, center.dy - size * 0.5)
          ..lineTo(center.dx + size * 0.10, center.dy - size * 0.05)
          ..lineTo(center.dx - size * 0.10, center.dy - size * 0.05)
          ..lineTo(center.dx + size * 0.25, center.dy + size * 0.5)
          ..lineTo(center.dx - size * 0.10, center.dy + size * 0.10)
          ..lineTo(center.dx + size * 0.10, center.dy + size * 0.10)
          ..close();
        canvas.drawPath(path, Paint()..color = const Color(0xFFFFEA00));
        break;
      case PowerType.rainbow:
        for (var i = 0; i < 5; i++) {
          final colors = [
            const Color(0xFFFF1744),
            const Color(0xFFFFEA00),
            const Color(0xFF00E676),
            const Color(0xFF00E5FF),
            const Color(0xFFD500F9),
          ];
          canvas.drawCircle(
            Offset(center.dx + (i - 2) * size * 0.18, center.dy),
            size * 0.10,
            Paint()..color = colors[i],
          );
        }
        break;
      case PowerType.none:
        break;
    }
  }

  static Path _starPath(Offset center, double radius, int points) {
    final path = Path();
    final innerRadius = radius * 0.45;
    for (var i = 0; i < points * 2; i++) {
      final angle = -math.pi / 2 + (i * math.pi / points);
      final r = i.isEven ? radius : innerRadius;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }
}
