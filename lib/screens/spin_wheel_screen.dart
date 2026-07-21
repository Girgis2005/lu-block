import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/lang_service.dart';
import '../services/storage_service.dart';
import '../services/theme_service.dart';
import '../widgets/lucy_character.dart';
import '../widgets/particles.dart';

class SpinWheelScreen extends StatefulWidget {
  final ThemeService themeService;
  final LangService langService;
  final StorageService storage;

  const SpinWheelScreen({
    super.key,
    required this.themeService,
    required this.langService,
    required this.storage,
  });

  @override
  State<SpinWheelScreen> createState() => _SpinWheelScreenState();
}

class _SpinWheelScreenState extends State<SpinWheelScreen> with SingleTickerProviderStateMixin {
  static const _lastSpinKey = 'lu_block_last_spin';

  static final List<_Slice> _slices = [
    _Slice(label: '+10', coins: 10, color: const Color(0xFFE74C3C)),
    _Slice(label: '+50', coins: 50, color: const Color(0xFFF39C12)),
    _Slice(label: '+25', coins: 25, color: const Color(0xFFF1C40F)),
    _Slice(label: '+100', coins: 100, color: const Color(0xFF2ECC71)),
    _Slice(label: '+15', coins: 15, color: const Color(0xFF1ABC9C)),
    _Slice(label: '+200', coins: 200, color: const Color(0xFF3498DB)),
    _Slice(label: '+30', coins: 30, color: const Color(0xFF9B59B6)),
    _Slice(label: '+75', coins: 75, color: const Color(0xFFE91E63)),
  ];

  late AnimationController _ctrl;
  bool _spinning = false;
  bool _alreadySpunToday = false;
  int? _wonIndex;
  final ParticleController _particles = ParticleController();

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _checkAvailability();
  }

  Future<void> _checkAvailability() async {
    final p = await SharedPreferences.getInstance();
    final last = p.getString(_lastSpinKey);
    final today = _todayKey();
    setState(() => _alreadySpunToday = last == today);
  }

  String _todayKey() {
    final n = DateTime.now();
    return '${n.year}-${n.month}-${n.day}';
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _spin() async {
    if (_spinning || _alreadySpunToday) return;
    setState(() {
      _spinning = true;
      _wonIndex = null;
    });
    final rng = Random();
    final winner = rng.nextInt(_slices.length);
    const fullSpins = 5;
    final sliceAngle = 2 * pi / _slices.length;
    final stop = fullSpins * 2 * pi + (_slices.length - winner) * sliceAngle;
    _animTarget = stop;
    _ctrl.value = 0;
    await _ctrl.animateTo(1, curve: Curves.easeOutQuart);
    setState(() {
      _wonIndex = winner;
      _spinning = false;
    });
    final coins = await widget.storage.getCoins();
    await widget.storage.setCoins(coins + _slices[winner].coins);
    final p = await SharedPreferences.getInstance();
    await p.setString(_lastSpinKey, _todayKey());
    setState(() => _alreadySpunToday = true);
    if (mounted) {
      final size = MediaQuery.of(context).size;
      _particles.emitConfettiRain(size, count: 60);
    }
  }

  double _animTarget = 0;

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
            lang.t('عجلة الحظ اليومية', 'Daily Spin'),
            style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
        body: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const LucyCharacter(mood: LucyMood.cheering, size: 90, speech: "Spin & win!"),
                  const SizedBox(height: 12),
                  Expanded(child: Center(child: _wheel(theme))),
                  if (_wonIndex != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        lang.t(
                          'كسبت ${_slices[_wonIndex!].coins} عملة!',
                          'You won ${_slices[_wonIndex!].coins} coins!',
                        ),
                        style: GoogleFonts.poppins(
                          color: const Color(0xFFFFD700),
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ElevatedButton(
                    onPressed: _alreadySpunToday || _spinning ? null : _spin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.accent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      disabledBackgroundColor: Colors.white12,
                      disabledForegroundColor: Colors.white38,
                    ),
                    child: Text(
                      _alreadySpunToday
                          ? lang.t('ارجع بكرة!', 'Come back tomorrow!')
                          : _spinning
                              ? '...'
                              : lang.t('لُف العجلة', 'SPIN'),
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 18),
                    ),
                  ),
                ],
              ),
            ),
            Positioned.fill(child: ParticleSystem(controller: _particles)),
          ],
        ),
      ),
    );
  }

  Widget _wheel(GameTheme theme) {
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) {
              final angle = _animTarget * Curves.easeOutQuart.transform(_ctrl.value);
              return Transform.rotate(
                angle: angle,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _WheelPainter(slices: _slices),
                ),
              );
            },
          ),
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 6,
                ),
              ],
            ),
            child: Icon(Icons.monetization_on, color: theme.accent, size: 30),
          ),
          Positioned(
            top: -4,
            child: SizedBox(
              width: 32,
              height: 36,
              child: CustomPaint(
                painter: _PointerPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Slice {
  final String label;
  final int coins;
  final Color color;
  _Slice({required this.label, required this.coins, required this.color});
}

class _WheelPainter extends CustomPainter {
  final List<_Slice> slices;
  _WheelPainter({required this.slices});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final sliceAngle = 2 * pi / slices.length;

    for (var i = 0; i < slices.length; i++) {
      final start = -pi / 2 + i * sliceAngle - sliceAngle / 2;
      final paint = Paint()..color = slices[i].color;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start, sliceAngle, true, paint,
      );
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.4);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start, sliceAngle, true, stroke,
      );

      final labelAngle = start + sliceAngle / 2;
      final labelRadius = radius * 0.65;
      final labelOffset = Offset(
        center.dx + cos(labelAngle) * labelRadius,
        center.dy + sin(labelAngle) * labelRadius,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: slices[i].label,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 22,
            shadows: [
              Shadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 3),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.save();
      canvas.translate(labelOffset.dx, labelOffset.dy);
      canvas.rotate(labelAngle + pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    canvas.drawCircle(
      center, radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = const Color(0xFFFFD700),
    );
  }

  @override
  bool shouldRepaint(covariant _WheelPainter old) => false;
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFFFD700));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.black,
    );
  }

  @override
  bool shouldRepaint(covariant _PointerPainter old) => false;
}
