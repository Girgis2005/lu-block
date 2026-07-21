import 'dart:math';
import 'package:flutter/material.dart';

class Particle {
  Offset position;
  Offset velocity;
  Color color;
  double size;
  double life;
  double rotation;
  double rotationSpeed;

  Particle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
    required this.life,
    this.rotation = 0,
    this.rotationSpeed = 0,
  });
}

class ParticleSystem extends StatefulWidget {
  final ParticleController controller;

  const ParticleSystem({super.key, required this.controller});

  @override
  State<ParticleSystem> createState() => _ParticleSystemState();
}

class _ParticleSystemState extends State<ParticleSystem> with SingleTickerProviderStateMixin {
  late AnimationController _ticker;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = AnimationController(vsync: this, duration: const Duration(days: 1))..forward();
    _ticker.addListener(_tick);
  }

  void _tick() {
    final now = _ticker.lastElapsedDuration ?? Duration.zero;
    final dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    if (dt <= 0) return;
    widget.controller.update(dt);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ticker.removeListener(_tick);
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ParticlePainter(particles: widget.controller.particles),
      ),
    );
  }
}

class ParticleController {
  final List<Particle> particles = [];
  final Random _rng = Random();

  void emitBurst(Offset origin, Color color, {int count = 16, double speed = 220}) {
    for (var i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * pi * 2;
      final s = speed * (0.5 + _rng.nextDouble() * 0.8);
      particles.add(Particle(
        position: origin,
        velocity: Offset(cos(angle) * s, sin(angle) * s - 50),
        color: color,
        size: 4 + _rng.nextDouble() * 6,
        life: 0.8 + _rng.nextDouble() * 0.4,
        rotation: _rng.nextDouble() * pi,
        rotationSpeed: (_rng.nextDouble() - 0.5) * 8,
      ));
    }
  }

  void emitConfettiRain(Size area, {int count = 40}) {
    final colors = [
      const Color(0xFFFF1744), const Color(0xFFFFEA00),
      const Color(0xFF00E676), const Color(0xFF00E5FF),
      const Color(0xFFD500F9), const Color(0xFFFF9100),
    ];
    for (var i = 0; i < count; i++) {
      particles.add(Particle(
        position: Offset(_rng.nextDouble() * area.width, -20),
        velocity: Offset((_rng.nextDouble() - 0.5) * 100, 150 + _rng.nextDouble() * 100),
        color: colors[_rng.nextInt(colors.length)],
        size: 5 + _rng.nextDouble() * 7,
        life: 2.0 + _rng.nextDouble() * 1.5,
        rotation: _rng.nextDouble() * pi,
        rotationSpeed: (_rng.nextDouble() - 0.5) * 10,
      ));
    }
  }

  void update(double dt) {
    final toRemove = <Particle>[];
    for (final p in particles) {
      p.position += p.velocity * dt;
      p.velocity = Offset(p.velocity.dx * 0.98, p.velocity.dy + 600 * dt);
      p.life -= dt;
      p.rotation += p.rotationSpeed * dt;
      if (p.life <= 0) toRemove.add(p);
    }
    particles.removeWhere(toRemove.contains);
  }

  void clear() => particles.clear();
}

class _ParticlePainter extends CustomPainter {
  final List<Particle> particles;

  _ParticlePainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final alpha = (p.life * 1.5).clamp(0.0, 1.0);
      final paint = Paint()..color = p.color.withValues(alpha: alpha);
      canvas.save();
      canvas.translate(p.position.dx, p.position.dy);
      canvas.rotate(p.rotation);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size),
          Radius.circular(p.size * 0.2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter old) => true;
}
