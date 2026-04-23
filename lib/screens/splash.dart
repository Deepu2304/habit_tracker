import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui';
import '../theme.dart';
import '../helpers.dart';
import 'welcome.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _r1c, _r2c, _r3c, _rotC, _textC, _partC;
  double _r1 = 0, _r2 = 0, _r3 = 0, _rot = 0, _burst = 0;
  final List<double> _lOp = List.filled(6, 0);
  final List<double> _lY = List.filled(6, 20);
  double _nameOp = 0, _tagOp = 0;
  bool _showRings = false;

  @override
  void initState() {
    super.initState();
    _r1c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _r2c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _r3c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _rotC = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
    _textC = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _partC = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _rotC.addListener(() => setState(() => _rot = _rotC.value * 2 * math.pi));
    _r1c.addListener(
      () => setState(
        () => _r1 = CurvedAnimation(
          parent: _r1c,
          curve: Curves.easeInOutCubic,
        ).value,
      ),
    );
    _r2c.addListener(
      () => setState(
        () => _r2 = CurvedAnimation(
          parent: _r2c,
          curve: Curves.easeInOutCubic,
        ).value,
      ),
    );
    _r3c.addListener(
      () => setState(
        () => _r3 = CurvedAnimation(
          parent: _r3c,
          curve: Curves.easeInOutCubic,
        ).value,
      ),
    );
    _partC.addListener(
      () => setState(
        () => _burst = CurvedAnimation(
          parent: _partC,
          curve: Curves.easeOut,
        ).value,
      ),
    );
    _textC.addListener(
      () => setState(() {
        _nameOp = Curves.easeOut.transform((_textC.value * 2).clamp(0, 1));
        _tagOp = Curves.easeOut.transform(
          ((_textC.value - 0.5) * 2).clamp(0, 1),
        );
      }),
    );
    _runSeq();
  }

  Future<void> _runSeq() async {
    await Future.delayed(const Duration(milliseconds: 300));
    for (int i = 0; i < 6; i++) {
      await Future.delayed(const Duration(milliseconds: 90));
      if (!mounted) return;
      final c = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 350),
      );
      final idx = i;
      c.addListener(() {
        if (!mounted) return;
        setState(() {
          _lOp[idx] = CurvedAnimation(parent: c, curve: Curves.easeOut).value;
          _lY[idx] =
              20 *
              (1 - CurvedAnimation(parent: c, curve: Curves.easeOutBack).value);
        });
      });
      c.forward();
    }
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _showRings = true;
      for (int i = 0; i < 6; i++) _lOp[i] = 0;
    });
    _r3c.forward();
    await Future.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;
    _r2c.forward();
    await Future.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;
    _r1c.forward();
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    _partC.forward();
    _textC.forward();
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(fadeRoute(const WelcomeScreen()));
  }

  @override
  void dispose() {
    _r1c.dispose();
    _r2c.dispose();
    _r3c.dispose();
    _rotC.dispose();
    _textC.dispose();
    _partC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = HabifyTheme().accent;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 180,
              height: 180,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (_showRings)
                    AnimatedBuilder(
                      animation: _rotC,
                      builder: (_, __) => CustomPaint(
                        size: const Size(180, 180),
                        painter: _SplashRings(
                          r1: _r1,
                          r2: _r2,
                          r3: _r3,
                          rot: _rot,
                          burst: _burst,
                          accent: accent,
                        ),
                      ),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(6, (i) {
                      const letters = ['H', 'a', 'b', 'i', 'f', 'y'];
                      return Transform.translate(
                        offset: Offset(0, _lY[i]),
                        child: Opacity(
                          opacity: _lOp[i],
                          child: _GlassTile(letter: letters[i], accent: accent),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 36),
            Opacity(
              opacity: _nameOp,
              child: Transform.translate(
                offset: Offset(0, 16 * (1 - _nameOp)),
                child: ShaderMask(
                  shaderCallback: (b) => LinearGradient(
                    colors: [accent, accent.withOpacity(0.7)],
                  ).createShader(b),
                  child: const Text(
                    'Habify',
                    style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Opacity(
              opacity: _tagOp,
              child: const Text(
                'Act. Repeat. Become.',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF8E9E98),
                  letterSpacing: 2.5,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassTile extends StatelessWidget {
  final String letter;
  final Color accent;
  const _GlassTile({required this.letter, required this.accent});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: 28,
          height: 36,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: accent.withOpacity(0.3)),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 10,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(10),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withOpacity(0.4),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Center(
                child: Text(
                  letter,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SplashRings extends CustomPainter {
  final double r1, r2, r3, rot, burst;
  final Color accent;
  const _SplashRings({
    required this.r1,
    required this.r2,
    required this.r3,
    required this.rot,
    required this.burst,
    required this.accent,
  });

  void _ring(
    Canvas c,
    Size s,
    double prog,
    double rad,
    double sw,
    Color col,
    double rm,
  ) {
    if (prog <= 0) return;
    final center = Offset(s.width / 2, s.height / 2);
    final r = rot * rm;
    c.drawCircle(
      center,
      rad,
      Paint()
        ..color = col.withOpacity(0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = sw,
    );
    c.drawArc(
      Rect.fromCircle(center: center, radius: rad),
      -math.pi / 2 + r,
      2 * math.pi * prog,
      false,
      Paint()
        ..shader = SweepGradient(
          startAngle: -math.pi / 2 + r,
          endAngle: 3 * math.pi / 2 + r,
          colors: [col.withOpacity(0.2), col, col.withOpacity(0.2)],
        ).createShader(Rect.fromCircle(center: center, radius: rad))
        ..style = PaintingStyle.stroke
        ..strokeWidth = sw
        ..strokeCap = StrokeCap.round,
    );
    if (prog > 0.03) {
      final ta = -math.pi / 2 + r + 2 * math.pi * prog;
      c.drawCircle(
        Offset(center.dx + rad * math.cos(ta), center.dy + rad * math.sin(ta)),
        sw * 0.55,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    if (r1 > 0.4)
      canvas.drawCircle(center, 5, Paint()..color = accent.withOpacity(0.7));
    _ring(canvas, size, r3, 32, 5, const Color(0xFFFFB347), -0.5);
    _ring(canvas, size, r2, 54, 7, accent.withOpacity(0.8), 0.35);
    _ring(canvas, size, r1, 76, 9, accent, 0.15);
    if (burst > 0) {
      final rng = math.Random(7);
      final cols = [accent, Colors.orange, Colors.teal, Colors.white];
      for (int i = 0; i < 16; i++) {
        final angle = (i / 16) * 2 * math.pi + rng.nextDouble() * 0.3;
        final dist = (50 + rng.nextDouble() * 40) * burst;
        canvas.drawCircle(
          Offset(
            center.dx + dist * math.cos(angle),
            center.dy + dist * math.sin(angle),
          ),
          (2 + rng.nextDouble() * 3) * (1 - burst * 0.5),
          Paint()
            ..color = cols[i % cols.length].withOpacity(
              (1 - burst).clamp(0, 1),
            ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_SplashRings o) => true;
}
