import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';
import 'dart:math' as math;
import 'dart:ui';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
  runApp(const HabifyApp());
}

// ── SOUND ENGINE ─────────────────────────────────────────────────
class SoundEngine {
  static final SoundEngine _i = SoundEngine._();
  factory SoundEngine() => _i;
  SoundEngine._();
  bool enabled = true;
  void tap() {
    if (!enabled) return;
    HapticFeedback.lightImpact();
  }

  void complete() {
    if (!enabled) return;
    HapticFeedback.heavyImpact();
  }

  void swipe() {
    if (!enabled) return;
    HapticFeedback.selectionClick();
  }

  void nav() {
    if (!enabled) return;
    HapticFeedback.lightImpact();
  }
}

// ── THEME ENGINE ─────────────────────────────────────────────────
enum AppThemeMode { light, dark, auto }

class HabifyTheme extends ChangeNotifier {
  static final HabifyTheme _i = HabifyTheme._();
  factory HabifyTheme() => _i;
  HabifyTheme._();

  Color _accent = const Color(0xFF52C9A0);
  AppThemeMode _themeMode = AppThemeMode.light;
  String _userName = 'Your Name';
  String _userEmail = 'you@email.com';

  Color get accent => _accent;
  AppThemeMode get themeMode => _themeMode;
  String get userName => _userName;
  String get userEmail => _userEmail;

  ThemeMode get materialThemeMode {
    switch (_themeMode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.auto:
        return ThemeMode.system;
    }
  }

  bool isDarkContext(BuildContext ctx) {
    if (_themeMode == AppThemeMode.auto) {
      return MediaQuery.of(ctx).platformBrightness == Brightness.dark;
    }
    return _themeMode == AppThemeMode.dark;
  }

  void setAccent(Color c) {
    _accent = c;
    notifyListeners();
  }

  void setThemeMode(AppThemeMode m) {
    _themeMode = m;
    notifyListeners();
  }

  void setUser(String n, String e) {
    _userName = n;
    _userEmail = e;
    notifyListeners();
  }

  Color bg(bool dark) =>
      dark ? const Color(0xFF0F1117) : const Color(0xFFF0F7F4);
  Color surface(bool dark) => dark ? const Color(0xFF1A1F2E) : Colors.white;
  Color cardBg(bool dark) => dark
      ? const Color(0xFF1E2535).withOpacity(0.9)
      : Colors.white.withOpacity(0.9);
  Color textPri(bool dark) =>
      dark ? const Color(0xFFF0F7F4) : const Color(0xFF1A2E25);
  Color textSec(bool dark) =>
      dark ? const Color(0xFF7A8FA6) : const Color(0xFF8E9E98);
  Color divider(bool dark) =>
      dark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.07);
  Color glassBorder(bool dark) =>
      dark ? Colors.white.withOpacity(0.12) : Colors.white.withOpacity(0.7);
  List<Color> headerGradient(bool dark) => dark
      ? [_accent.withOpacity(0.3), _accent.withOpacity(0.05)]
      : [_accent.withOpacity(0.2), _accent.withOpacity(0.03)];

  static const themeColors = [
    Color(0xFF52C9A0),
    Color(0xFF4ECDC4),
    Color(0xFF45B7D1),
    Color(0xFF7C5CFC),
    Color(0xFFB19CD9),
    Color(0xFF6BCB77),
    Color(0xFFFFB347),
    Color(0xFFE879A0),
  ];
}

// ── APP ──────────────────────────────────────────────────────────
class HabifyApp extends StatefulWidget {
  const HabifyApp({super.key});
  @override
  State<HabifyApp> createState() => _HabifyAppState();
}

class _HabifyAppState extends State<HabifyApp> {
  @override
  void initState() {
    super.initState();
    HabifyTheme().addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final th = HabifyTheme();
    return MaterialApp(
      title: 'Habify',
      debugShowCheckedModeBanner: false,
      themeMode: th.materialThemeMode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: th.bg(false),
        colorScheme: ColorScheme.fromSeed(
          seedColor: th.accent,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: th.bg(true),
        colorScheme: ColorScheme.fromSeed(
          seedColor: th.accent,
          brightness: Brightness.dark,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// SPLASH
// ════════════════════════════════════════════════════════════════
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
    Navigator.of(context).pushReplacement(_fadeRoute(const WelcomeScreen()));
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

// ════════════════════════════════════════════════════════════════
// WELCOME
// ════════════════════════════════════════════════════════════════
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    return Scaffold(
      backgroundColor: th.surface(dark),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const Spacer(flex: 2),
              ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: accent.withOpacity(0.3)),
                    ),
                    child: const Center(
                      child: Text('🌿', style: TextStyle(fontSize: 42)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Habify',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  color: th.textPri(dark),
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Act. Repeat. Become.',
                style: TextStyle(
                  fontSize: 15,
                  color: th.textSec(dark),
                  letterSpacing: 1,
                ),
              ),
              const Spacer(flex: 2),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  '🔥 Streaks',
                  '🧠 AI Coach',
                  '📊 Stats',
                  '💧 Smart Habits',
                  '🏃 Health',
                ].map((f) => _GlassChip(label: f)).toList(),
              ),
              const Spacer(flex: 2),
              _PrimaryBtn(
                label: 'Create Account',
                onTap: () {
                  SoundEngine().tap();
                  Navigator.push(context, _slideUpRoute(const SignUpScreen()));
                },
              ),
              const SizedBox(height: 12),
              _OutlineBtn(
                label: 'I already have an account',
                onTap: () {
                  SoundEngine().tap();
                  Navigator.push(context, _slideUpRoute(const LoginScreen()));
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// SIGN UP
// ════════════════════════════════════════════════════════════════
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameC = TextEditingController();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  bool _obs = true, _loading = false;

  void _signUp() async {
    if (_nameC.text.isEmpty || _emailC.text.isEmpty || _passC.text.isEmpty)
      return;
    SoundEngine().tap();
    setState(() => _loading = true);
    HabifyTheme().setUser(_nameC.text.trim(), _emailC.text.trim());
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(_fadeRoute(const OnboardingFlow()));
  }

  @override
  void dispose() {
    _nameC.dispose();
    _emailC.dispose();
    _passC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return Scaffold(
      backgroundColor: th.surface(dark),
      appBar: _appBar(context, ''),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                'Create your\naccount',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: th.textPri(dark),
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'It only takes a minute',
                style: TextStyle(fontSize: 15, color: th.textSec(dark)),
              ),
              const SizedBox(height: 36),
              _Field(
                ctrl: _nameC,
                label: 'Full name',
                hint: 'Your name',
                icon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: 14),
              _Field(
                ctrl: _emailC,
                label: 'Email',
                hint: 'you@email.com',
                icon: Icons.mail_outline_rounded,
                type: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),
              _Field(
                ctrl: _passC,
                label: 'Password',
                hint: '8+ characters',
                icon: Icons.lock_outline_rounded,
                obs: _obs,
                suffix: IconButton(
                  icon: Icon(
                    _obs
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: th.textSec(dark),
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obs = !_obs),
                ),
              ),
              const SizedBox(height: 28),
              _PrimaryBtn(
                label: _loading ? 'Creating...' : 'Continue →',
                onTap: _loading ? null : _signUp,
              ),
              const SizedBox(height: 24),
              _OrDivider(),
              const SizedBox(height: 20),
              _SocialBtn(
                label: 'Continue with Google',
                icon: '🔵',
                onTap: _signUp,
              ),
              const SizedBox(height: 10),
              _SocialBtn(
                label: 'Continue with Apple',
                icon: '🍎',
                onTap: _signUp,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// LOGIN
// ════════════════════════════════════════════════════════════════
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  bool _obs = true, _loading = false;

  void _login() async {
    SoundEngine().tap();
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushAndRemoveUntil(_fadeRoute(const MainShell()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return Scaffold(
      backgroundColor: th.surface(dark),
      appBar: _appBar(context, ''),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                'Welcome\nback 👋',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: th.textPri(dark),
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Sign in to continue your streak',
                style: TextStyle(fontSize: 15, color: th.textSec(dark)),
              ),
              const SizedBox(height: 36),
              _Field(
                ctrl: _emailC,
                label: 'Email',
                hint: 'you@email.com',
                icon: Icons.mail_outline_rounded,
                type: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),
              _Field(
                ctrl: _passC,
                label: 'Password',
                hint: 'Your password',
                icon: Icons.lock_outline_rounded,
                obs: _obs,
                suffix: IconButton(
                  icon: Icon(
                    _obs
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: th.textSec(dark),
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obs = !_obs),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: Text(
                    'Forgot password?',
                    style: TextStyle(color: HabifyTheme().accent, fontSize: 13),
                  ),
                ),
              ),
              _PrimaryBtn(
                label: _loading ? 'Signing in...' : 'Sign In',
                onTap: _loading ? null : _login,
              ),
              const SizedBox(height: 24),
              _OrDivider(),
              const SizedBox(height: 20),
              _SocialBtn(
                label: 'Continue with Google',
                icon: '🔵',
                onTap: _login,
              ),
              const SizedBox(height: 10),
              _SocialBtn(
                label: 'Continue with Apple',
                icon: '🍎',
                onTap: _login,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// ONBOARDING
// ════════════════════════════════════════════════════════════════
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});
  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow>
    with SingleTickerProviderStateMixin {
  int _cur = 0;
  bool _trans = false;
  final Map<int, dynamic> _ans = {};
  late AnimationController _fc;
  late Animation<double> _fa;

  static const _qs = [
    {
      'q': 'What brings you to Habify?',
      'sub': 'We\'ll build your perfect habit plan',
      'type': 'single',
      'icon': '🌟',
      'options': [
        '💪 Get healthier',
        '🎯 Be more productive',
        '🧠 Build discipline',
        '🧘 Reduce stress',
        '🏆 Achieve a big goal',
        '✨ Better lifestyle',
      ],
    },
    {
      'q': 'How consistent have you been?',
      'sub': 'Honesty helps us help you better',
      'type': 'single',
      'icon': '📊',
      'options': [
        '😅 I always quit in a week',
        '📅 I manage a month or so',
        '👍 Fairly consistent',
        '🔥 Very disciplined',
      ],
    },
    {
      'q': 'How often do you procrastinate?',
      'sub': 'This shapes your reminder strategy',
      'type': 'single',
      'icon': '⏳',
      'options': ['😬 Almost always', '😐 Often', '🙂 Sometimes', '😎 Rarely'],
    },
    {
      'q': 'When do you usually wake up?',
      'sub': 'We\'ll schedule morning habits around this',
      'type': 'single',
      'icon': '🌅',
      'options': [
        '🌄 Before 6 AM',
        '☀️ 6–7 AM',
        '🌤 7–8 AM',
        '🌞 8–9 AM',
        '😴 After 9 AM',
      ],
    },
    {
      'q': 'When do you usually sleep?',
      'sub': 'No notifications after your bedtime',
      'type': 'single',
      'icon': '🌙',
      'options': [
        '🌙 Before 10 PM',
        '🌛 10–11 PM',
        '🌜 11 PM–12 AM',
        '🦉 After midnight',
      ],
    },
    {
      'q': 'What stops you from being consistent?',
      'sub': 'Select all that apply',
      'type': 'multi',
      'icon': '🚧',
      'options': [
        '😴 Laziness',
        '🧠 Just forgetting',
        '📉 No motivation',
        '⏰ Too busy',
        '😰 Overwhelmed',
        '👥 No accountability',
        '📱 Too many distractions',
        '💔 No support',
      ],
    },
    {
      'q': 'How physically active are you?',
      'sub': 'Sets your baseline fitness goals',
      'type': 'single',
      'icon': '🏃',
      'options': [
        '🛋 Not active at all',
        '🚶 Light walks occasionally',
        '🏃 Exercise 2–3x a week',
        '💪 Daily workout',
      ],
    },
    {
      'q': 'What motivation style works for you?',
      'sub': 'Your AI coach will speak this way',
      'type': 'single',
      'icon': '🧠',
      'options': [
        '🔥 Tough love — push me hard',
        '🤗 Gentle encouragement',
        '📊 Data & stats',
        '💬 Inspiring quotes',
      ],
    },
    {
      'q': 'How much free time do you have daily?',
      'sub': 'We won\'t overload your schedule',
      'type': 'single',
      'icon': '⏰',
      'options': [
        '⚡ Less than 30 min',
        '🕐 30–60 min',
        '🕑 1–2 hours',
        '🌿 More than 2 hours',
      ],
    },
    {
      'q': 'How committed are you right now?',
      'sub': 'Your honest answer makes Habify smarter',
      'type': 'single',
      'icon': '🚀',
      'options': [
        '👀 Just exploring',
        '🤔 Somewhat interested',
        '✅ Ready to try',
        '💪 Very committed',
        '🚀 All in — no excuses',
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _fc = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _fa = CurvedAnimation(parent: _fc, curve: Curves.easeInOut);
    _fc.value = 1.0;
  }

  @override
  void dispose() {
    _fc.dispose();
    super.dispose();
  }

  Future<void> _goTo(int i) async {
    if (_trans) return;
    _trans = true;
    SoundEngine().nav();
    await _fc.reverse();
    if (!mounted) return;
    setState(() => _cur = i);
    await Future.delayed(const Duration(milliseconds: 40));
    await _fc.forward();
    _trans = false;
  }

  void _sel(String opt) {
    final q = _qs[_cur];
    if (q['type'] == 'multi') {
      final cur = List<String>.from(_ans[_cur] ?? []);
      setState(() {
        cur.contains(opt) ? cur.remove(opt) : cur.add(opt);
        _ans[_cur] = cur;
      });
      SoundEngine().tap();
    } else {
      _ans[_cur] = opt;
      SoundEngine().tap();
      if (_cur < _qs.length - 1)
        _goTo(_cur + 1);
      else
        _finish();
    }
  }

  bool _isSel(String o) {
    final a = _ans[_cur];
    if (a is List) return a.contains(o);
    return a == o;
  }

  bool get _hasAns {
    final a = _ans[_cur];
    if (a == null) return false;
    if (a is List) return (a as List).isNotEmpty;
    return true;
  }

  void _finish() => Navigator.of(
    context,
  ).pushReplacement(_fadeRoute(ResultsScreen(answers: Map.from(_ans))));

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    final q = _qs[_cur];
    final isMulti = q['type'] == 'multi';

    return Scaffold(
      backgroundColor: th.surface(dark),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: _cur > 0 ? () => _goTo(_cur - 1) : null,
                    child: AnimatedOpacity(
                      opacity: _cur > 0 ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: _GlassBox(
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 14,
                          color: th.textSec(dark),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (_cur + 1) / _qs.length,
                        backgroundColor: accent.withOpacity(0.1),
                        valueColor: AlwaysStoppedAnimation(accent),
                        minHeight: 3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    '${_cur + 1}/${_qs.length}',
                    style: TextStyle(color: th.textSec(dark), fontSize: 12),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FadeTransition(
                opacity: _fa,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _GlassBox(
                        width: 52,
                        height: 52,
                        radius: 16,
                        child: Text(
                          q['icon'] as String,
                          style: const TextStyle(fontSize: 26),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        q['q'] as String,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: th.textPri(dark),
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        q['sub'] as String,
                        style: TextStyle(fontSize: 14, color: th.textSec(dark)),
                      ),
                      if (isMulti) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFB347).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Select all that apply',
                            style: TextStyle(
                              color: Color(0xFFFFB347),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      ...(q['options'] as List<String>).map((opt) {
                        final sel = _isSel(opt);
                        return GestureDetector(
                          onTap: () => _sel(opt),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 10,
                                  sigmaY: 10,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 15,
                                  ),
                                  decoration: BoxDecoration(
                                    color: sel
                                        ? accent.withOpacity(0.12)
                                        : th.cardBg(dark),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: sel
                                          ? accent
                                          : th.glassBorder(dark),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          opt,
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: sel
                                                ? th.textPri(dark)
                                                : th.textSec(dark),
                                            fontWeight: sel
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                      AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 150,
                                        ),
                                        width: 22,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          color: sel
                                              ? accent
                                              : Colors.transparent,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: sel
                                                ? accent
                                                : th.divider(dark),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: sel
                                            ? const Icon(
                                                Icons.check_rounded,
                                                color: Colors.white,
                                                size: 13,
                                              )
                                            : null,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      if (isMulti && _hasAns) ...[
                        const SizedBox(height: 12),
                        _PrimaryBtn(
                          label: _cur < _qs.length - 1
                              ? 'Continue →'
                              : 'Finish →',
                          onTap: () {
                            if (_cur < _qs.length - 1)
                              _goTo(_cur + 1);
                            else
                              _finish();
                          },
                        ),
                      ],
                    ],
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

// ════════════════════════════════════════════════════════════════
// RESULTS
// ════════════════════════════════════════════════════════════════
class ResultsScreen extends StatefulWidget {
  final Map<int, dynamic> answers;
  const ResultsScreen({super.key, required this.answers});
  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade, _bar;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _fade = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0, 0.4, curve: Curves.easeOut),
    );
    _bar = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
    );
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  double _sc(String a, Map<String, double> m) {
    for (final e in m.entries) {
      if (a.contains(e.key)) return e.value;
    }
    return 0.3;
  }

  Map<String, double> get _cur => {
    'Consistency': _sc(widget.answers[1]?.toString() ?? '', {
      'quit': 0.12,
      'month': 0.32,
      'Fairly': 0.62,
      'disciplined': 0.85,
    }),
    'Discipline': _sc(widget.answers[2]?.toString() ?? '', {
      'Almost': 0.1,
      'Often': 0.3,
      'Sometimes': 0.58,
      'Rarely': 0.85,
    }),
    'Sleep': _sc(widget.answers[4]?.toString() ?? '', {
      'Before 10': 0.88,
      '10 –': 0.72,
      '11 PM': 0.48,
      'midnight': 0.22,
    }),
    'Activity': _sc(widget.answers[6]?.toString() ?? '', {
      'Not': 0.1,
      'Light': 0.32,
      '2–3': 0.62,
      'Daily': 0.88,
    }),
    'Focus': _sc(widget.answers[2]?.toString() ?? '', {
      'Almost': 0.1,
      'Often': 0.3,
      'Sometimes': 0.58,
      'Rarely': 0.85,
    }),
    'Mindfulness': 0.28,
  };

  Map<String, double> get _proj {
    final com = _sc(widget.answers[9]?.toString() ?? '', {
      'exploring': 0.1,
      'Somewhat': 0.28,
      'Ready': 0.5,
      'Very': 0.72,
      'All in': 0.95,
    });
    final t = _sc(widget.answers[8]?.toString() ?? '', {
      'Less': 0.18,
      '30': 0.48,
      '1 –': 0.72,
      'More': 0.95,
    });
    final boost = 0.25 + com * 0.35 + t * 0.15;
    return _cur.map((k, v) => MapEntry(k, (v + boost).clamp(0.0, 1.0)));
  }

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    final c = _cur;
    final p = _proj;
    final avgC = c.values.reduce((a, b) => a + b) / c.length;
    final avgP = p.values.reduce((a, b) => a + b) / p.length;
    final lift = ((avgP - avgC) * 100).round();

    return Scaffold(
      backgroundColor: th.surface(dark),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Habit Profile',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: th.textPri(dark),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Here's where you stand and where you'll go.",
                  style: TextStyle(
                    fontSize: 14,
                    color: th.textSec(dark),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                AnimatedBuilder(
                  animation: _bar,
                  builder: (_, __) => _GlassCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Projected improvement',
                                style: TextStyle(
                                  color: th.textSec(dark),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '+$lift% in 30 days',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: accent,
                                ),
                              ),
                              Text(
                                'Based on your lifestyle & goals',
                                style: TextStyle(
                                  color: th.textSec(dark),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Text('🚀', style: TextStyle(fontSize: 40)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _Dot(
                      color: Colors.grey.withOpacity(0.4),
                      label: 'You today',
                    ),
                    const SizedBox(width: 20),
                    _Dot(color: accent, label: 'After 30 days'),
                  ],
                ),
                const SizedBox(height: 16),
                AnimatedBuilder(
                  animation: _bar,
                  builder: (_, __) => Column(
                    children: c.keys
                        .map(
                          (k) => _StatBar(
                            label: k,
                            current: c[k]! * _bar.value,
                            projected: p[k]! * _bar.value,
                            accent: accent,
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 28),
                _PrimaryBtn(
                  label: "Let's build your habits →",
                  onTap: () => Navigator.of(context).pushAndRemoveUntil(
                    _fadeRoute(const MainShell()),
                    (_) => false,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// MAIN SHELL
// ════════════════════════════════════════════════════════════════
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  static const _icons = [
    Icons.home_rounded,
    Icons.bar_chart_rounded,
    Icons.people_rounded,
    Icons.grid_view_rounded,
    Icons.settings_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    final screens = [
      const HomeScreen(),
      const StatsScreen(),
      const GroupScreen(),
      const TrackerScreen(),
      const SettingsScreen(),
    ];
    return Scaffold(
      backgroundColor: th.bg(dark),
      body: IndexedStack(index: _tab, children: screens),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: th.surface(dark).withOpacity(0.85),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: th.glassBorder(dark)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(5, (i) {
                  final active = _tab == i;
                  return GestureDetector(
                    onTap: () {
                      SoundEngine().nav();
                      setState(() => _tab = i);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? accent.withOpacity(0.15)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        _icons[i],
                        color: active ? accent : th.textSec(dark),
                        size: 22,
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// HOME SCREEN
// ════════════════════════════════════════════════════════════════
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ConfettiController _confettiCtrl;

  // Filter state
  String _statusFilter = 'All'; // All, Unmet, Met
  String _timeFilter = 'All'; // All, Now, Morning, Afternoon, Evening

  final List<Map<String, dynamic>> _habits = [
    {
      'name': 'Drink 2.5L water',
      'type': 'water',
      'progress': 0.0,
      'done': false,
      'streak': 3,
      'emoji': '💧',
      'color': const Color(0xFF45B7D1),
      'goal': '2.5L',
      'time': 'Morning',
    },
    {
      'name': 'Exercise 30 min',
      'type': 'exercise',
      'progress': 0.0,
      'done': false,
      'streak': 7,
      'emoji': '🏃',
      'color': const Color(0xFF52C9A0),
      'goal': '30min',
      'time': 'Morning',
    },
    {
      'name': 'Read 20 minutes',
      'type': 'time',
      'progress': 0.0,
      'done': false,
      'streak': 1,
      'emoji': '📚',
      'color': const Color(0xFFB19CD9),
      'goal': '20min',
      'time': 'Afternoon',
    },
    {
      'name': 'Meditate 10 min',
      'type': 'time',
      'progress': 0.0,
      'done': false,
      'streak': 5,
      'emoji': '🧘',
      'color': const Color(0xFFFFB347),
      'goal': '10min',
      'time': 'Evening',
    },
    {
      'name': 'Sleep by 11 PM',
      'type': 'binary',
      'progress': 0.0,
      'done': false,
      'streak': 2,
      'emoji': '🌙',
      'color': const Color(0xFF7C5CFC),
      'goal': 'done',
      'time': 'Evening',
    },
  ];

  final _weekDays = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredHabits {
    return _habits.where((h) {
      // Status filter
      if (_statusFilter == 'Met' && h['done'] == false) return false;
      if (_statusFilter == 'Unmet' && h['done'] == true) return false;
      // Time filter
      if (_timeFilter != 'All' &&
          _timeFilter != 'Now' &&
          h['time'] != _timeFilter)
        return false;
      return true;
    }).toList();
  }

  // TAP = instant 100% complete (toggle)
  void _tap(int index) {
    final i = _habits.indexOf(_filteredHabits[index]);
    SoundEngine().tap();
    final wasDown = _habits[i]['done'] as bool;
    setState(() {
      _habits[i]['done'] = !wasDown;
      _habits[i]['progress'] = wasDown ? 0.0 : 1.0;
    });
    if (!wasDown) {
      SoundEngine().complete();
      _confettiCtrl.play();
    }
  }

  // DRAG = slow progress, fast swipe = instant complete
  void _onDrag(int index, double dx, double w, double velocity) {
    final i = _habits.indexOf(_filteredHabits[index]);
    final prog = (dx / w).clamp(0.0, 1.0);
    final wasDown = _habits[i]['done'] as bool;
    setState(() {
      _habits[i]['progress'] = prog;
    });
    if (!wasDown && (velocity > 800 || prog >= 0.98)) {
      setState(() {
        _habits[i]['done'] = true;
        _habits[i]['progress'] = 1.0;
      });
      SoundEngine().complete();
      _confettiCtrl.play();
    }
  }

  String _label(Map h) {
    final p = h['progress'] as double;
    switch (h['type']) {
      case 'water':
        return '${(p * 2.5).toStringAsFixed(1)}/${h['goal']}';
      case 'time':
        return '${(p * 30).round()}min/${h['goal']}';
      case 'exercise':
        return '${(p * 100).round()}%';
      default:
        return (h['done'] as bool) ? 'Done ✓' : '0/${h['goal']}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    final now = DateTime.now();
    final done = _habits.where((h) => h['done'] == true).length;
    final total = _habits.length;
    final filtered = _filteredHabits;

    return Scaffold(
      backgroundColor: th.bg(dark),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // ── Header ───────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      Text(
                        'Today',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: th.textPri(dark),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '$done/$total',
                        style: TextStyle(
                          fontSize: 13,
                          color: th.textSec(dark),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _GlassBox(
                        child: const Text('😊', style: TextStyle(fontSize: 20)),
                      ),
                    ],
                  ),
                ),

                // ── Week strip ───────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (i) {
                      final day = now.subtract(
                        Duration(days: now.weekday - 1 - i),
                      );
                      final isToday = day.day == now.day;
                      return Column(
                        children: [
                          Text(
                            _weekDays[i],
                            style: TextStyle(
                              fontSize: 11,
                              color: th.textSec(dark),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 5),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: isToday
                                  ? accent.withOpacity(0.15)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isToday
                                    ? accent
                                    : accent.withOpacity(0.2),
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                '${day.day}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isToday ? accent : th.textSec(dark),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 14),

                // ── Status filters (inline, no dropdown) ─────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status row
                      Row(
                        children: [
                          Text(
                            'Status ',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: th.textSec(dark),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ...['All', 'Unmet', 'Met'].map(
                            (s) => Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: _FilterChip(
                                label: s,
                                active: _statusFilter == s,
                                accent: accent,
                                onTap: () {
                                  SoundEngine().tap();
                                  setState(() => _statusFilter = s);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Time row
                      Row(
                        children: [
                          Text(
                            'Time   ',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: th.textSec(dark),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children:
                                    [
                                          'All',
                                          'Now',
                                          'Morning',
                                          'Afternoon',
                                          'Evening',
                                        ]
                                        .map(
                                          (s) => Padding(
                                            padding: const EdgeInsets.only(
                                              right: 6,
                                            ),
                                            child: _FilterChip(
                                              label: s,
                                              active: _timeFilter == s,
                                              accent: accent,
                                              onTap: () {
                                                SoundEngine().tap();
                                                setState(() => _timeFilter = s);
                                              },
                                            ),
                                          ),
                                        )
                                        .toList(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // ── Habit list ───────────────────────────────────
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('🎉', style: const TextStyle(fontSize: 48)),
                              const SizedBox(height: 12),
                              Text(
                                _statusFilter == 'Met' && done == 0
                                    ? 'No completed habits yet'
                                    : _statusFilter == 'Unmet' && done == total
                                    ? 'All habits complete!'
                                    : 'No habits for this filter',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: th.textSec(dark),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: filtered.length,
                          itemBuilder: (ctx, i) => _DragHabitCard(
                            habit: filtered[i],
                            label: _label(filtered[i]),
                            onTap: () => _tap(i),
                            onDrag: (dx, w, vel) => _onDrag(i, dx, w, vel),
                          ),
                        ),
                ),
              ],
            ),
          ),

          // ── Confetti ─────────────────────────────────────────
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiCtrl,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              numberOfParticles: 30,
              colors: [
                accent,
                const Color(0xFFFFB347),
                const Color(0xFFFF6B9D),
                Colors.white,
                const Color(0xFF45B7D1),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: 'ai',
            onPressed: () {
              SoundEngine().tap();
            },
            backgroundColor: const Color(0xFFFFB347).withOpacity(0.9),
            child: const Text('💡', style: TextStyle(fontSize: 18)),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: 'add',
            onPressed: () {
              SoundEngine().tap();
            },
            backgroundColor: accent.withOpacity(0.9),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }
}

// ── Filter Chip ───────────────────────────────────────────────────
class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final Color accent;
  final VoidCallback onTap;
  const _FilterChip({
    required this.label,
    required this.active,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? accent
              : (dark ? Colors.white.withOpacity(0.07) : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? accent : th.divider(dark)),
          boxShadow: active
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? Colors.white : th.textSec(dark),
          ),
        ),
      ),
    );
  }
}

// ── DRAG HABIT CARD ───────────────────────────────────────────────
class _DragHabitCard extends StatefulWidget {
  final Map<String, dynamic> habit;
  final VoidCallback onTap;
  final Function(double dx, double w, double velocity) onDrag;
  final String label;
  const _DragHabitCard({
    required this.habit,
    required this.onTap,
    required this.onDrag,
    required this.label,
  });
  @override
  State<_DragHabitCard> createState() => _DragHabitCardState();
}

class _DragHabitCardState extends State<_DragHabitCard>
    with SingleTickerProviderStateMixin {
  bool _isDragging = false;
  double _dragTotalDx = 0;
  late AnimationController _bounceCtrl;
  late Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _bounceAnim = Tween<double>(
      begin: 1.0,
      end: 1.03,
    ).animate(CurvedAnimation(parent: _bounceCtrl, curve: Curves.elasticOut));
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.habit;
    final prog = h['progress'] as double;
    final done = h['done'] as bool;
    final col = h['color'] as Color;
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();

    return GestureDetector(
      onTap: () {
        if (!_isDragging && _dragTotalDx < 10) {
          _bounceCtrl.forward(from: 0);
          widget.onTap();
        }
      },
      onHorizontalDragStart: (d) {
        _isDragging = true;
        _dragTotalDx = 0;
        SoundEngine().swipe();
      },
      onHorizontalDragUpdate: (d) {
        _dragTotalDx += d.delta.dx.abs();
        final w = context.size?.width ?? 300;
        final dx = (prog * w + d.delta.dx).clamp(0.0, w);
        widget.onDrag(dx, w, 0);
      },
      onHorizontalDragEnd: (d) {
        final velocity = d.velocity.pixelsPerSecond.dx;
        final w = context.size?.width ?? 300;
        widget.onDrag(prog * w, w, velocity);
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted)
            setState(() {
              _isDragging = false;
              _dragTotalDx = 0;
            });
        });
        if (velocity > 800) _bounceCtrl.forward(from: 0);
      },
      child: ScaleTransition(
        scale: _bounceAnim,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.only(bottom: 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: done ? col.withOpacity(0.15) : th.cardBg(dark),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: done ? col.withOpacity(0.4) : th.glassBorder(dark),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Drag progress fill
                    if (prog > 0 && !done)
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: prog,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    col.withOpacity(0.3),
                                    col.withOpacity(0.08),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Text(
                            h['emoji'],
                            style: const TextStyle(fontSize: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  h['name'],
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: done
                                        ? th.textSec(dark)
                                        : th.textPri(dark),
                                    decoration: done
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                if (prog > 0 && !done)
                                  Text(
                                    widget.label,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: col,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              const Text('🔥', style: TextStyle(fontSize: 13)),
                              const SizedBox(width: 2),
                              Text(
                                '${h['streak']}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: col,
                                ),
                              ),
                              const SizedBox(width: 10),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: done ? col : Colors.transparent,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: done ? col : th.divider(dark),
                                    width: 1.5,
                                  ),
                                ),
                                child: done
                                    ? const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 15,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// STATS SCREEN
// ════════════════════════════════════════════════════════════════
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    final now = DateTime.now();

    return Scaffold(
      backgroundColor: th.bg(dark),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _GlassBox(
                  child: Icon(Icons.swap_vert_rounded, color: accent, size: 20),
                ),
                Text(
                  'Overall',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: th.textPri(dark),
                  ),
                ),
                _GlassBox(
                  child: Icon(Icons.add_rounded, color: accent, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _GlassCard(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(
                        Icons.chevron_left_rounded,
                        color: Color(0xFF8E9E98),
                      ),
                      Text(
                        '${now.month.toString().padLeft(2, '0')}/${now.year}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: th.textPri(dark),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFF8E9E98),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                        .map(
                          (d) => Expanded(
                            child: Center(
                              child: Text(
                                d,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: th.textSec(dark),
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(
                    5,
                    (w) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: List.generate(7, (d) {
                          final dd = w * 7 + d + 1;
                          if (dd > 31) return const Expanded(child: SizedBox());
                          final isToday = dd == now.day;
                          return Expanded(
                            child: Center(
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: dd <= now.day
                                        ? accent.withOpacity(0.35)
                                        : Colors.transparent,
                                  ),
                                  color: isToday
                                      ? accent.withOpacity(0.12)
                                      : Colors.transparent,
                                ),
                                child: Center(
                                  child: Text(
                                    '$dd',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isToday
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                      color: isToday
                                          ? accent
                                          : th.textPri(dark),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _GlassCard(
              child: Column(
                children: [
                  SizedBox(
                    height: 160,
                    child: CustomPaint(
                      painter: _BigRing(
                        progress: 0.0,
                        accent: accent,
                        textColor: th.textPri(dark),
                        subColor: th.textSec(dark),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatTile(
                        icon: '🏅',
                        label: 'Best Streaks',
                        value: '0',
                        unit: 'Day',
                        color: const Color(0xFFFFB347),
                      ),
                      _StatTile(
                        icon: '📅',
                        label: 'Perfect Days',
                        value: '0',
                        unit: 'Day',
                        color: const Color(0xFF45B7D1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatTile(
                        icon: '✅',
                        label: 'Habits Done',
                        value: '0',
                        unit: '',
                        color: const Color(0xFF4ECDC4),
                      ),
                      _StatTile(
                        icon: '📈',
                        label: 'Daily Average',
                        value: '0',
                        unit: '',
                        color: const Color(0xFFB19CD9),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(color: th.divider(dark)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Done Today',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: th.textPri(dark),
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            'More',
                            style: TextStyle(color: accent, fontSize: 13),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: accent,
                            size: 18,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No habits data',
                    style: TextStyle(color: th.textSec(dark), fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// GROUP SCREEN
// ════════════════════════════════════════════════════════════════
class GroupScreen extends StatelessWidget {
  const GroupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: AppBar(
        backgroundColor: th.bg(dark),
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Group',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: th.textPri(dark),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: _GlassBox(
              child: Icon(Icons.add_rounded, color: accent, size: 18),
            ),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _GlassBox(
              width: 120,
              height: 120,
              radius: 60,
              child: Icon(
                Icons.people_outline_rounded,
                color: accent.withOpacity(0.5),
                size: 56,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "It's always nice to have\nsomeone by your side.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: th.textSec(dark),
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap + to invite a friend.',
              style: TextStyle(fontSize: 14, color: accent),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// TRACKER SCREEN
// ════════════════════════════════════════════════════════════════
class TrackerScreen extends StatelessWidget {
  const TrackerScreen({super.key});

  static const _habits = [
    {
      'name': 'Walk',
      'emoji': '🚶',
      'color': Color(0xFF4ECDC4),
      'done': [true, true, true, true, true, true, true],
    },
    {
      'name': 'Yoga',
      'emoji': '🧘',
      'color': Color(0xFFFFB347),
      'done': [true, true, true, true, true, true, false],
    },
    {
      'name': 'Water',
      'emoji': '💧',
      'color': Color(0xFF45B7D1),
      'done': [true, true, false, true, true, false, false],
    },
    {
      'name': 'Read',
      'emoji': '📚',
      'color': Color(0xFFB19CD9),
      'done': [true, false, true, true, false, false, false],
    },
    {
      'name': 'Move',
      'emoji': '💪',
      'color': Color(0xFF52C9A0),
      'done': [false, true, true, false, false, false, false],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;

    return Scaffold(
      backgroundColor: th.bg(dark),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: ['Weekly', 'Monthly', 'Yearly'].map((t) {
                final active = t == 'Weekly';
                return Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Column(
                    children: [
                      Text(
                        t,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: active
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: active ? th.textPri(dark) : th.textSec(dark),
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (active)
                        Container(
                          width: 24,
                          height: 2,
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            _GlassCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      const SizedBox(width: 80),
                      ...['M', 'T', 'W', 'T', 'F', 'S', 'S'].map(
                        (d) => Expanded(
                          child: Center(
                            child: Text(
                              d,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: th.textSec(dark),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 36),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ..._habits.map((h) {
                    final doneList = h['done'] as List<bool>;
                    final allDone = doneList.every((d) => d);
                    final col = h['color'] as Color;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 80,
                            child: Row(
                              children: [
                                Text(
                                  h['emoji'] as String,
                                  style: const TextStyle(fontSize: 16),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    h['name'] as String,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: th.textPri(dark),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...List.generate(
                            7,
                            (i) => Expanded(
                              child: Center(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: doneList[i]
                                        ? col
                                        : col.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 36,
                            child: allDone
                                ? const Center(
                                    child: Text(
                                      '✨',
                                      style: TextStyle(fontSize: 14),
                                    ),
                                  )
                                : null,
                          ),
                        ],
                      ),
                    );
                  }),
                  Divider(color: th.divider(dark)),
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _MiniStat(value: '89%', label: 'Met', color: accent),
                        _MiniStat(
                          value: '3d',
                          label: 'Best Day',
                          color: const Color(0xFF45B7D1),
                        ),
                        _MiniStat(
                          value: '50',
                          label: 'Total Done',
                          color: const Color(0xFF4ECDC4),
                        ),
                        _MiniStat(
                          value: '7d',
                          label: 'Best Streak',
                          color: const Color(0xFFFFB347),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// HEALTH DASHBOARD
// ════════════════════════════════════════════════════════════════
class HealthDashboard extends StatefulWidget {
  const HealthDashboard({super.key});
  @override
  State<HealthDashboard> createState() => _HealthDashboardState();
}

class _HealthDashboardState extends State<HealthDashboard>
    with TickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  final int _steps = 7840;
  final int _stepGoal = 10000;
  final double _water = 1.8;
  final double _waterGoal = 2.5;
  final double _sleep = 7.2;
  final double _sleepGoal = 8.0;
  final int _calories = 420;
  final int _calorieGoal = 600;
  final int _heartRate = 72;
  final int _streak = 7;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulse = Tween<double>(
      begin: 0.95,
      end: 1.05,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF0A0E1A) : const Color(0xFFF0F7F4),
      appBar: _appBar(context, 'Health'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title + pulse
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Health',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: th.textPri(dark),
                        letterSpacing: -1,
                        height: 1,
                      ),
                    ),
                    Text(
                      'Dashboard',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: accent,
                        letterSpacing: -1,
                        height: 1,
                      ),
                    ),
                  ],
                ),
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (_, __) => Transform.scale(
                    scale: _pulse.value,
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6B6B).withOpacity(0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFFF6B6B).withOpacity(0.4),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('❤️', style: TextStyle(fontSize: 20)),
                          Text(
                            '$_heartRate',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFFF6B6B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Steps hero
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        accent.withOpacity(0.8),
                        accent.withOpacity(0.4),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('👟', style: TextStyle(fontSize: 28)),
                              const SizedBox(height: 8),
                              Text(
                                '$_steps',
                                style: const TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: -2,
                                  height: 1,
                                ),
                              ),
                              Text(
                                'steps today',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            width: 90,
                            height: 90,
                            child: CustomPaint(
                              painter: _ArcPainter(
                                progress: _steps / _stepGoal,
                                color: Colors.white,
                                trackColor: Colors.white.withOpacity(0.2),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: (_steps / _stepGoal).clamp(0.0, 1.0),
                          backgroundColor: Colors.white.withOpacity(0.2),
                          valueColor: const AlwaysStoppedAnimation(
                            Colors.white,
                          ),
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${(_steps / _stepGoal * 100).round()}% of $_stepGoal goal',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2x2 grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
              children: [
                _HealthTile(
                  icon: '💧',
                  label: 'Water',
                  value: '${_water}L',
                  sub: '/$_waterGoal goal',
                  progress: _water / _waterGoal,
                  color: const Color(0xFF45B7D1),
                ),
                _HealthTile(
                  icon: '🔥',
                  label: 'Calories',
                  value: '$_calories',
                  sub: '/$_calorieGoal kcal',
                  progress: _calories / _calorieGoal,
                  color: const Color(0xFFFF8C42),
                ),
                _HealthTile(
                  icon: '😴',
                  label: 'Sleep',
                  value: '${_sleep}h',
                  sub: '/$_sleepGoal goal',
                  progress: _sleep / _sleepGoal,
                  color: const Color(0xFF7C5CFC),
                ),
                _HealthTile(
                  icon: '🔥',
                  label: 'Streak',
                  value: '$_streak',
                  sub: 'days in a row',
                  progress: _streak / 30,
                  color: const Color(0xFFFFB347),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Mood tracker
            _GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How are you feeling?',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: th.textPri(dark),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: ['😴', '😔', '😐', '🙂', '😄']
                        .map(
                          (e) => GestureDetector(
                            onTap: () {
                              SoundEngine().tap();
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: accent.withOpacity(0.1),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: accent.withOpacity(0.2),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  e,
                                  style: const TextStyle(fontSize: 24),
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Weekly bar chart
            _GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weekly Activity',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: th.textPri(dark),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su']
                        .asMap()
                        .entries
                        .map((e) {
                          final heights = [0.4, 0.7, 0.5, 0.9, 0.6, 0.3, 0.8];
                          final isToday = e.key == DateTime.now().weekday - 1;
                          return Column(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 600),
                                width: 28,
                                height: 80 * heights[e.key],
                                decoration: BoxDecoration(
                                  color: isToday
                                      ? accent
                                      : accent.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                e.value,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isToday ? accent : th.textSec(dark),
                                  fontWeight: isToday
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                            ],
                          );
                        })
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthTile extends StatelessWidget {
  final String icon, label, value, sub;
  final double progress;
  final Color color;
  const _HealthTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: th.cardBg(dark),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(color: color.withOpacity(0.1), blurRadius: 12),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(icon, style: const TextStyle(fontSize: 22)),
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: CustomPaint(
                      painter: _ArcPainter(
                        progress: progress,
                        color: color,
                        trackColor: color.withOpacity(0.15),
                        strokeWidth: 4,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: th.textPri(dark),
                ),
              ),
              Text(
                sub,
                style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                label,
                style: TextStyle(fontSize: 12, color: th.textSec(dark)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double progress, strokeWidth;
  final Color color, trackColor;
  const _ArcPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    this.strokeWidth = 8,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = (math.min(size.width, size.height) - strokeWidth) / 2;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -math.pi / 2,
        2 * math.pi * progress.clamp(0, 1),
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_ArcPainter o) => o.progress != progress;
}

// ════════════════════════════════════════════════════════════════
// WIDGET GALLERY
// ════════════════════════════════════════════════════════════════
class WidgetThemePage extends StatefulWidget {
  const WidgetThemePage({super.key});
  @override
  State<WidgetThemePage> createState() => _WidgetThemePageState();
}

class _WidgetThemePageState extends State<WidgetThemePage> {
  int _selected = 0;

  final List<Map<String, dynamic>> _widgets = [
    {
      'name': 'Steps Counter',
      'icon': '👟',
      'desc': 'Daily step count with ring progress',
    },
    {
      'name': 'Water Intake',
      'icon': '💧',
      'desc': 'Track hydration throughout the day',
    },
    {
      'name': 'Sleep Tracker',
      'icon': '😴',
      'desc': 'Sleep duration and quality score',
    },
    {'name': 'Calories', 'icon': '🔥', 'desc': 'Calories burned vs daily goal'},
    {
      'name': 'Mood Tracker',
      'icon': '😊',
      'desc': 'Daily mood log with emoji picker',
    },
    {
      'name': 'Streak Counter',
      'icon': '🏆',
      'desc': 'Current and best streak counter',
    },
    {
      'name': 'Weekly Progress',
      'icon': '📊',
      'desc': 'Bar chart of weekly habit completion',
    },
    {'name': 'Heart Rate', 'icon': '❤️', 'desc': 'Resting heart rate monitor'},
    {
      'name': 'Custom Widget',
      'icon': '✨',
      'desc': 'Build your own widget from scratch',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;

    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: _appBar(context, 'Widget Gallery'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: _GlassCard(
              child: Column(
                children: [
                  Text(
                    'Preview',
                    style: TextStyle(fontSize: 13, color: th.textSec(dark)),
                  ),
                  const SizedBox(height: 16),
                  _WidgetPreview(
                    widgetData: _widgets[_selected],
                    accent: accent,
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1,
              ),
              itemCount: _widgets.length,
              itemBuilder: (ctx, i) {
                final w = _widgets[i];
                final active = _selected == i;
                return GestureDetector(
                  onTap: () {
                    SoundEngine().tap();
                    setState(() => _selected = i);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: active
                          ? accent.withOpacity(0.12)
                          : th.cardBg(dark),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: active ? accent : th.glassBorder(dark),
                        width: active ? 2 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(w['icon'], style: const TextStyle(fontSize: 28)),
                        const SizedBox(height: 6),
                        Text(
                          w['name'],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: active ? accent : th.textPri(dark),
                          ),
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WidgetPreview extends StatelessWidget {
  final Map<String, dynamic> widgetData;
  final Color accent;
  const _WidgetPreview({required this.widgetData, required this.accent});

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final name = widgetData['name'] as String;

    if (name == 'Custom Widget') {
      return _CustomWidgetMaker(accent: accent);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent.withOpacity(0.15), accent.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Text(widgetData['icon'], style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: th.textPri(dark),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widgetData['desc'],
                  style: TextStyle(fontSize: 12, color: th.textSec(dark)),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: 0.65,
                    backgroundColor: accent.withOpacity(0.15),
                    valueColor: AlwaysStoppedAnimation(accent),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomWidgetMaker extends StatefulWidget {
  final Color accent;
  const _CustomWidgetMaker({required this.accent});
  @override
  State<_CustomWidgetMaker> createState() => _CustomWidgetMakerState();
}

class _CustomWidgetMakerState extends State<_CustomWidgetMaker> {
  String _icon = '⭐';
  String _name = 'My Widget';
  String _type = 'Progress';
  final _types = ['Progress', 'Counter', 'Toggle', 'Timer', 'Note'];

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = widget.accent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Custom Widget Builder',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: th.textPri(dark),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accent.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Text(_icon, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: th.textPri(dark),
                    ),
                  ),
                  Text(_type, style: TextStyle(fontSize: 12, color: accent)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(
              'Icon: ',
              style: TextStyle(fontSize: 13, color: th.textSec(dark)),
            ),
            ...['⭐', '🎯', '💡', '🏅', '📝', '🧪', '💊', '🎵'].map(
              (e) => GestureDetector(
                onTap: () {
                  SoundEngine().tap();
                  setState(() => _icon = e);
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _icon == e
                        ? accent.withOpacity(0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _icon == e ? accent : Colors.transparent,
                    ),
                  ),
                  child: Text(e, style: const TextStyle(fontSize: 18)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(
              'Type: ',
              style: TextStyle(fontSize: 13, color: th.textSec(dark)),
            ),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _types
                      .map(
                        (t) => GestureDetector(
                          onTap: () {
                            SoundEngine().tap();
                            setState(() => _type = t);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _type == t ? accent : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: _type == t ? accent : th.divider(dark),
                              ),
                            ),
                            child: Text(
                              t,
                              style: TextStyle(
                                fontSize: 11,
                                color: _type == t
                                    ? Colors.white
                                    : th.textSec(dark),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _PrimaryBtn(
          label: 'Save Widget',
          onTap: () {
            SoundEngine().complete();
          },
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════
// SETTINGS SCREEN
// ════════════════════════════════════════════════════════════════
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _safetyLock = false, _appBadge = false, _confetti = true, _sound = true;
  String _weekBar = 'Last 7 days';

  void _go(BuildContext ctx, Widget page) {
    SoundEngine().nav();
    Navigator.push(ctx, _slideRightRoute(page));
  }

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;

    return Scaffold(
      backgroundColor: th.bg(dark),
      body: ListView(
        children: [
          // Profile header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: th.headerGradient(dark),
              ),
            ),
            child: Row(
              children: [
                ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accent.withOpacity(0.5),
                          width: 2,
                        ),
                      ),
                      child: const Center(
                        child: Text('😊', style: TextStyle(fontSize: 28)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              th.userName,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: th.textPri(dark),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.edit_outlined, size: 16, color: accent),
                        ],
                      ),
                      Text(
                        th.userEmail,
                        style: TextStyle(fontSize: 13, color: th.textSec(dark)),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _go(context, const HealthDashboard()),
                  child: _GlassBox(
                    child: const Text('❤️', style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          _SGroup(
            title: 'App',
            items: [
              _STile(
                icon: Icons.list_alt_rounded,
                label: 'Habit Manager',
                onTap: () => _go(context, const HabitManagerPage()),
              ),
              _STile(
                icon: Icons.palette_outlined,
                label: 'Theme',
                onTap: () => _go(context, const ThemePage()),
              ),
              _STile(
                icon: Icons.widgets_outlined,
                label: 'Widget Gallery',
                onTap: () => _go(context, const WidgetThemePage()),
              ),
              _STile(
                icon: Icons.tune_rounded,
                label: 'Page & Function',
                onTap: () => _go(context, const PageFunctionPage()),
              ),
              _STile(
                icon: Icons.cloud_sync_outlined,
                label: 'iCloud Sync',
                trailing: Text(
                  'Disabled',
                  style: TextStyle(color: accent, fontSize: 13),
                ),
              ),
            ],
          ),

          _SGroup(
            title: 'Preferences',
            items: [
              _STile(
                icon: Icons.language_rounded,
                label: 'Language',
                trailing: const Text(
                  'English',
                  style: TextStyle(color: Color(0xFF8E9E98), fontSize: 13),
                ),
              ),
              _STile(
                icon: Icons.lock_outline_rounded,
                label: 'Safety Lock',
                trailing: Switch(
                  value: _safetyLock,
                  onChanged: (v) {
                    SoundEngine().tap();
                    setState(() => _safetyLock = v);
                  },
                  activeColor: accent,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              _STile(
                icon: Icons.upload_outlined,
                label: 'Export Data',
                onTap: () => _go(context, const ExportPage()),
              ),
              _STile(
                icon: Icons.group_work_outlined,
                label: 'Group Manager',
                onTap: () => _go(context, const GroupManagerPage()),
              ),
            ],
          ),

          _SGroup(
            title: 'Display',
            items: [
              _STile(
                icon: Icons.view_week_outlined,
                label: 'Home Week Bar',
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: ['Last 7 days', 'This Week'].map((o) {
                    final active = _weekBar == o;
                    return GestureDetector(
                      onTap: () {
                        SoundEngine().tap();
                        setState(() => _weekBar = o);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(left: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: active ? accent : th.bg(dark),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          o,
                          style: TextStyle(
                            fontSize: 11,
                            color: active ? Colors.white : th.textSec(dark),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              _STile(
                icon: Icons.notifications_none_rounded,
                label: 'App Badge',
                trailing: Switch(
                  value: _appBadge,
                  onChanged: (v) {
                    SoundEngine().tap();
                    setState(() => _appBadge = v);
                  },
                  activeColor: accent,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              _STile(
                icon: Icons.celebration_outlined,
                label: 'Confetti Animation',
                trailing: Switch(
                  value: _confetti,
                  onChanged: (v) {
                    SoundEngine().tap();
                    setState(() => _confetti = v);
                  },
                  activeColor: accent,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              _STile(
                icon: Icons.volume_up_outlined,
                label: 'Sound',
                trailing: Switch(
                  value: _sound,
                  onChanged: (v) {
                    SoundEngine().tap();
                    setState(() => _sound = v);
                    SoundEngine().enabled = v;
                  },
                  activeColor: accent,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              _STile(
                icon: Icons.calendar_today_outlined,
                label: 'Start of Week',
                trailing: const Text(
                  'Monday',
                  style: TextStyle(color: Color(0xFF8E9E98), fontSize: 13),
                ),
              ),
              _STile(
                icon: Icons.schedule_rounded,
                label: 'Daily Reset Time',
                trailing: const Text(
                  '00:00 am',
                  style: TextStyle(color: Color(0xFF8E9E98), fontSize: 13),
                ),
              ),
            ],
          ),

          _SGroup(
            title: 'Notifications',
            items: [
              _STile(
                icon: Icons.notifications_active_outlined,
                label: 'Daily Notification',
                onTap: () => _go(context, const NotificationsPage()),
              ),
              _STile(
                icon: Icons.beach_access_outlined,
                label: 'Vacation Mode',
                onTap: () => _go(context, const VacationModePage()),
              ),
              _STile(
                icon: Icons.touch_app_outlined,
                label: 'Tap on Notification',
                trailing: const Text(
                  'Open habit page',
                  style: TextStyle(color: Color(0xFF8E9E98), fontSize: 12),
                ),
              ),
            ],
          ),

          _SGroup(
            title: 'About',
            items: [
              _STile(
                icon: Icons.help_outline_rounded,
                label: 'Usage Tips',
                onTap: () => _go(context, const UsageTipsPage()),
              ),
              _STile(
                icon: Icons.quiz_outlined,
                label: 'FAQs',
                onTap: () => _go(context, const FAQsPage()),
              ),
              _STile(
                icon: Icons.mail_outline_rounded,
                label: 'Contact Us',
                onTap: () => _go(context, const ContactPage()),
              ),
              _STile(
                icon: Icons.share_outlined,
                label: 'Share',
                onTap: () => _go(context, const SharePage()),
              ),
              _STile(
                icon: Icons.star_outline_rounded,
                label: 'Review & Support',
                trailing: const Text(
                  'V 1.0.0',
                  style: TextStyle(color: Color(0xFF8E9E98), fontSize: 12),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Row(
              children: [
                Expanded(
                  child: _DangerBtn(
                    label: 'Reset App',
                    color: const Color(0xFFFF6B6B),
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DangerBtn(
                    label: 'Fix Stats',
                    color: const Color(0xFFFFB347),
                    onTap: () {},
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// SETTINGS SUB-PAGES
// ════════════════════════════════════════════════════════════════
class ThemePage extends StatefulWidget {
  const ThemePage({super.key});
  @override
  State<ThemePage> createState() => _ThemePageState();
}

class _ThemePageState extends State<ThemePage> {
  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;

    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: _appBar(context, 'Theme'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appearance',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: th.textPri(dark),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _ModeBtn(
                        icon: Icons.wb_sunny_outlined,
                        label: 'Light',
                        active: th.themeMode == AppThemeMode.light,
                        onTap: () {
                          HabifyTheme().setThemeMode(AppThemeMode.light);
                          SoundEngine().tap();
                          setState(() {});
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ModeBtn(
                        icon: Icons.nightlight_round,
                        label: 'Dark',
                        active: th.themeMode == AppThemeMode.dark,
                        onTap: () {
                          HabifyTheme().setThemeMode(AppThemeMode.dark);
                          SoundEngine().tap();
                          setState(() {});
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ModeBtn(
                        icon: Icons.brightness_auto,
                        label: 'Auto',
                        active: th.themeMode == AppThemeMode.auto,
                        onTap: () {
                          HabifyTheme().setThemeMode(AppThemeMode.auto);
                          SoundEngine().tap();
                          setState(() {});
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Theme Color',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: th.textPri(dark),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Changes accent color throughout the app',
                  style: TextStyle(fontSize: 12, color: th.textSec(dark)),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: HabifyTheme.themeColors.map((c) {
                    final active = th.accent == c;
                    return GestureDetector(
                      onTap: () {
                        SoundEngine().tap();
                        HabifyTheme().setAccent(c);
                        setState(() {});
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: active
                                ? th.textPri(dark)
                                : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: active
                              ? [
                                  BoxShadow(
                                    color: c.withOpacity(0.5),
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : [],
                        ),
                        child: active
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 22,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Preview',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: th.textPri(dark),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: accent.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Text('🌿', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Morning Walk',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: th.textPri(dark),
                              ),
                            ),
                            Text(
                              '5,000 steps',
                              style: TextStyle(fontSize: 12, color: accent),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Done',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ModeBtn({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final accent = HabifyTheme().accent;
    final th = HabifyTheme();
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? accent.withOpacity(0.12) : th.bg(dark),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? accent : Colors.transparent),
        ),
        child: Column(
          children: [
            Icon(icon, color: active ? accent : th.textSec(dark), size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: active ? accent : th.textSec(dark),
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HabitManagerPage extends StatelessWidget {
  const HabitManagerPage({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    final habits = [
      '💧 Drink 2.5L water',
      '🏃 Exercise 30 min',
      '📚 Read 20 minutes',
      '🧘 Meditate 10 min',
      '🌙 Sleep by 11 PM',
    ];
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: _appBar(context, 'Habit Manager'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _GlassCard(
            child: Column(
              children: habits
                  .map(
                    (h) => _STile(
                      icon: Icons.drag_handle_rounded,
                      label: h,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit_outlined, color: accent, size: 18),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFFF6B6B),
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
          _PrimaryBtn(
            label: '+ Add New Habit',
            onTap: () {
              SoundEngine().tap();
            },
          ),
        ],
      ),
    );
  }
}

class PageFunctionPage extends StatefulWidget {
  const PageFunctionPage({super.key});
  @override
  State<PageFunctionPage> createState() => _PageFunctionPageState();
}

class _PageFunctionPageState extends State<PageFunctionPage> {
  final Map<String, bool> _tabs = {
    'Home': true,
    'Stats': true,
    'Groups': true,
    'Tracker': true,
  };
  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: _appBar(context, 'Page & Function'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Show / Hide Tabs',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: th.textPri(dark),
                  ),
                ),
                const SizedBox(height: 12),
                ..._tabs.entries.map(
                  (e) => _STile(
                    icon: Icons.tab_outlined,
                    label: e.key,
                    trailing: Switch(
                      value: e.value,
                      onChanged: (v) {
                        SoundEngine().tap();
                        setState(() => _tabs[e.key] = v);
                      },
                      activeColor: accent,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool _daily = true, _reminders = true, _achievements = true;
  TimeOfDay _time = const TimeOfDay(hour: 8, minute: 0);
  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: _appBar(context, 'Notifications'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _GlassCard(
            child: Column(
              children: [
                _STile(
                  icon: Icons.notifications_active_outlined,
                  label: 'Daily Reminder',
                  trailing: Switch(
                    value: _daily,
                    onChanged: (v) {
                      SoundEngine().tap();
                      setState(() => _daily = v);
                    },
                    activeColor: accent,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                _STile(
                  icon: Icons.alarm_outlined,
                  label: 'Reminder Time',
                  trailing: GestureDetector(
                    onTap: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: _time,
                      );
                      if (t != null) setState(() => _time = t);
                    },
                    child: Text(
                      _time.format(context),
                      style: TextStyle(
                        color: accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                _STile(
                  icon: Icons.emoji_events_outlined,
                  label: 'Achievement Alerts',
                  trailing: Switch(
                    value: _achievements,
                    onChanged: (v) {
                      SoundEngine().tap();
                      setState(() => _achievements = v);
                    },
                    activeColor: accent,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                _STile(
                  icon: Icons.repeat_outlined,
                  label: 'Habit Reminders',
                  trailing: Switch(
                    value: _reminders,
                    onChanged: (v) {
                      SoundEngine().tap();
                      setState(() => _reminders = v);
                    },
                    activeColor: accent,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class VacationModePage extends StatefulWidget {
  const VacationModePage({super.key});
  @override
  State<VacationModePage> createState() => _VacationModePageState();
}

class _VacationModePageState extends State<VacationModePage> {
  bool _enabled = false;
  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: _appBar(context, 'Vacation Mode'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _GlassCard(
            child: Column(
              children: [
                _STile(
                  icon: Icons.beach_access_outlined,
                  label: 'Enable Vacation Mode',
                  trailing: Switch(
                    value: _enabled,
                    onChanged: (v) {
                      SoundEngine().tap();
                      setState(() => _enabled = v);
                    },
                    activeColor: accent,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                if (_enabled) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(
                      'Streaks paused and no reminders will be sent.',
                      style: TextStyle(
                        fontSize: 13,
                        color: th.textSec(dark),
                        height: 1.5,
                      ),
                    ),
                  ),
                  _STile(
                    icon: Icons.date_range_outlined,
                    label: 'Start Date',
                    trailing: Text(
                      'Today',
                      style: TextStyle(color: accent, fontSize: 13),
                    ),
                  ),
                  _STile(
                    icon: Icons.event_outlined,
                    label: 'End Date',
                    trailing: Text(
                      'Pick date',
                      style: TextStyle(color: accent, fontSize: 13),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!_enabled)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Column(
                  children: [
                    const Text('🏖', style: TextStyle(fontSize: 60)),
                    const SizedBox(height: 16),
                    Text(
                      'Take a break without\nbreaking your streaks.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: th.textSec(dark),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ExportPage extends StatelessWidget {
  const ExportPage({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: _appBar(context, 'Export Data'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _GlassCard(
            child: Column(
              children: [
                _STile(
                  icon: Icons.table_chart_outlined,
                  label: 'Export as CSV',
                  onTap: () {
                    SoundEngine().tap();
                  },
                ),
                _STile(
                  icon: Icons.picture_as_pdf_outlined,
                  label: 'Export as PDF',
                  onTap: () {
                    SoundEngine().tap();
                  },
                ),
                _STile(
                  icon: Icons.file_copy_outlined,
                  label: 'Export as JSON',
                  onTap: () {
                    SoundEngine().tap();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GroupManagerPage extends StatelessWidget {
  const GroupManagerPage({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: _appBar(context, 'Group Manager'),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('👥', style: TextStyle(fontSize: 60)),
            const SizedBox(height: 16),
            Text(
              'No groups yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: th.textPri(dark),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create accountability groups',
              style: TextStyle(fontSize: 14, color: th.textSec(dark)),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: _PrimaryBtn(
                label: 'Create Group',
                onTap: () {
                  SoundEngine().tap();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UsageTipsPage extends StatelessWidget {
  const UsageTipsPage({super.key});
  static const _tips = [
    {
      'icon': '👆',
      'title': 'Tap to complete',
      'desc': 'Tap any habit card to instantly mark it 100% done.',
    },
    {
      'icon': '👉',
      'title': 'Swipe to progress',
      'desc':
          'Swipe right slowly for partial progress. Fast swipe = instant complete.',
    },
    {
      'icon': '🔥',
      'title': 'Build streaks',
      'desc': 'Complete habits every day. Don\'t break the chain!',
    },
    {
      'icon': '🧠',
      'title': 'AI Coach',
      'desc': 'Tap 💡 on home for personalized AI suggestions.',
    },
    {
      'icon': '📊',
      'title': 'Track progress',
      'desc': 'Visit Stats tab for monthly rate, best streaks, and more.',
    },
    {
      'icon': '🎨',
      'title': 'Personalize',
      'desc': 'Settings → Theme to change color and Light/Dark/Auto mode.',
    },
  ];
  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: _appBar(context, 'Usage Tips'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: _tips
            .map(
              (t) => _GlassCard(
                child: Row(
                  children: [
                    Text(t['icon']!, style: const TextStyle(fontSize: 32)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t['title']!,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: th.textPri(dark),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            t['desc']!,
                            style: TextStyle(
                              fontSize: 13,
                              color: th.textSec(dark),
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class FAQsPage extends StatefulWidget {
  const FAQsPage({super.key});
  @override
  State<FAQsPage> createState() => _FAQsPageState();
}

class _FAQsPageState extends State<FAQsPage> {
  int _open = -1;
  static const _faqs = [
    {
      'q': 'How do streaks work?',
      'a':
          'A streak counts consecutive days you complete a habit. Miss a day and it resets to 0. Use Vacation Mode to pause.',
    },
    {
      'q': 'Can I add custom habits?',
      'a':
          'Yes! Tap + on the home screen to add any custom habit with your own name, emoji, and goal.',
    },
    {
      'q': 'How does the AI coach work?',
      'a':
          'AI uses your onboarding answers and habit history to send personalized motivation messages.',
    },
    {
      'q': 'Will my data be saved?',
      'a':
          'Firebase sync coming in Phase 2. Currently saved locally on your device.',
    },
    {
      'q': 'How do I change the theme?',
      'a': 'Settings → Theme → pick a color and Light/Dark/Auto mode.',
    },
    {
      'q': 'What are the filter options?',
      'a':
          'On the home screen use Status (All/Unmet/Met) and Time (All/Morning/Afternoon/Evening) filters to view specific habits.',
    },
  ];
  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: _appBar(context, 'FAQs'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: List.generate(
          _faqs.length,
          (i) => GestureDetector(
            onTap: () {
              SoundEngine().tap();
              setState(() => _open = _open == i ? -1 : i);
            },
            child: _GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _faqs[i]['q']!,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: th.textPri(dark),
                          ),
                        ),
                      ),
                      Icon(
                        _open == i
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: accent,
                        size: 20,
                      ),
                    ],
                  ),
                  if (_open == i) ...[
                    const SizedBox(height: 10),
                    Text(
                      _faqs[i]['a']!,
                      style: TextStyle(
                        fontSize: 14,
                        color: th.textSec(dark),
                        height: 1.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: _appBar(context, 'Contact Us'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _GlassCard(
            child: Column(
              children: [
                _STile(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email Support',
                  trailing: Text(
                    'support@habify.app',
                    style: TextStyle(color: accent, fontSize: 12),
                  ),
                ),
                _STile(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: 'Live Chat',
                  onTap: () {
                    SoundEngine().tap();
                  },
                ),
                _STile(
                  icon: Icons.bug_report_outlined,
                  label: 'Report a Bug',
                  onTap: () {
                    SoundEngine().tap();
                  },
                ),
                _STile(
                  icon: Icons.lightbulb_outline_rounded,
                  label: 'Suggest Feature',
                  onTap: () {
                    SoundEngine().tap();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SharePage extends StatelessWidget {
  const SharePage({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: _appBar(context, 'Share Habify'),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: _GlassCard(
          child: Column(
            children: [
              const SizedBox(height: 24),
              const Text('🌿', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              Text(
                'Share Habify',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: th.textPri(dark),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Help others build better habits',
                style: TextStyle(fontSize: 14, color: th.textSec(dark)),
              ),
              const SizedBox(height: 24),
              _PrimaryBtn(
                label: 'Share the App 🚀',
                onTap: () {
                  SoundEngine().tap();
                },
              ),
              const SizedBox(height: 12),
              _OutlineBtn(
                label: 'Copy Link',
                onTap: () {
                  SoundEngine().tap();
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// SHARED WIDGETS
// ════════════════════════════════════════════════════════════════
class _GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? margin;
  const _GlassCard({required this.child, this.margin});

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return Container(
      margin: margin ?? const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: th.cardBg(dark),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: th.glassBorder(dark)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _GlassBox extends StatelessWidget {
  final Widget child;
  final double? width, height;
  final double radius;
  const _GlassBox({
    required this.child,
    this.width,
    this.height,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: width ?? 36,
          height: height ?? 36,
          decoration: BoxDecoration(
            color: th.surface(dark).withOpacity(0.7),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: th.glassBorder(dark)),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _GlassChip extends StatelessWidget {
  final String label;
  const _GlassChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final accent = HabifyTheme().accent;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent.withOpacity(0.2)),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: accent,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _PrimaryBtn extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  const _PrimaryBtn({required this.label, this.onTap});
  @override
  State<_PrimaryBtn> createState() => _PrimaryBtnState();
}

class _PrimaryBtnState extends State<_PrimaryBtn>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _s;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _s = Tween<double>(
      begin: 1,
      end: 0.97,
    ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = HabifyTheme().accent;
    return GestureDetector(
      onTapDown: (_) => _c.forward(),
      onTapUp: (_) {
        _c.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _c.reverse(),
      child: ScaleTransition(
        scale: _s,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: widget.onTap == null
                    ? Colors.grey.withOpacity(0.3)
                    : accent,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Center(
                child: Text(
                  widget.label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlineBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _OutlineBtn({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: th.divider(dark)),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: th.textSec(dark),
            ),
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label, hint;
  final IconData icon;
  final bool obs;
  final Widget? suffix;
  final TextInputType? type;
  const _Field({
    required this.ctrl,
    required this.label,
    required this.hint,
    required this.icon,
    this.obs = false,
    this.suffix,
    this.type,
  });

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: th.textSec(dark),
          ),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Container(
              decoration: BoxDecoration(
                color: th.bg(dark),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: th.glassBorder(dark)),
              ),
              child: TextField(
                controller: ctrl,
                obscureText: obs,
                keyboardType: type,
                style: TextStyle(fontSize: 15, color: th.textPri(dark)),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: TextStyle(color: th.textSec(dark), fontSize: 15),
                  prefixIcon: Icon(icon, color: th.textSec(dark), size: 20),
                  suffixIcon: suffix,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SocialBtn extends StatelessWidget {
  final String label, icon;
  final VoidCallback onTap;
  const _SocialBtn({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: th.bg(dark),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: th.glassBorder(dark)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(icon, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: th.textPri(dark),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return Row(
      children: [
        Expanded(child: Divider(color: th.divider(dark))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'or',
            style: TextStyle(color: th.textSec(dark), fontSize: 13),
          ),
        ),
        Expanded(child: Divider(color: th.divider(dark))),
      ],
    );
  }
}

class _SGroup extends StatelessWidget {
  final String title;
  final List<Widget> items;
  const _SGroup({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8, left: 4),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: th.textSec(dark),
                letterSpacing: 0.5,
              ),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: th.cardBg(dark),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: th.glassBorder(dark)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(children: items),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _STile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  const _STile({
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return GestureDetector(
      onTap: () {
        if (onTap != null) {
          SoundEngine().tap();
          onTap!();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: th.divider(dark), width: 0.5),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: th.textSec(dark)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 15, color: th.textPri(dark)),
              ),
            ),
            if (trailing != null)
              trailing!
            else if (onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                color: th.textSec(dark),
                size: 18,
              ),
          ],
        ),
      ),
    );
  }
}

class _DangerBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _DangerBtn({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        SoundEngine().tap();
        onTap();
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  final String label;
  const _Dot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: th.textSec(dark), fontSize: 12)),
      ],
    );
  }
}

class _StatBar extends StatelessWidget {
  final String label;
  final double current, projected;
  final Color accent;
  const _StatBar({
    required this.label,
    required this.current,
    required this.projected,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: th.textPri(dark),
                ),
              ),
              Text(
                '${(projected * 100).round()}%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Stack(
              children: [
                Container(height: 7, color: th.bg(dark)),
                FractionallySizedBox(
                  widthFactor: projected,
                  child: Container(
                    height: 7,
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: current,
                  child: Container(
                    height: 7,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [accent, accent.withOpacity(0.6)],
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                'Now: ${(current * 100).round()}%',
                style: TextStyle(
                  color: th.textSec(dark).withOpacity(0.6),
                  fontSize: 11,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Goal: ${(projected * 100).round()}%',
                style: TextStyle(color: accent.withOpacity(0.6), fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String icon, label, value, unit;
  final Color color;
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return Column(
      children: [
        ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.4)),
              ),
              child: Center(
                child: Text(icon, style: const TextStyle(fontSize: 20)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: th.textPri(dark),
              ),
            ),
            if (unit.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 3, left: 2),
                child: Text(
                  unit,
                  style: TextStyle(
                    fontSize: 12,
                    color: th.textSec(dark),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
        Text(label, style: TextStyle(fontSize: 12, color: th.textSec(dark))),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String value, label;
  final Color color;
  const _MiniStat({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(label, style: TextStyle(color: th.textSec(dark), fontSize: 11)),
      ],
    );
  }
}

class _BigRing extends CustomPainter {
  final double progress;
  final Color accent, textColor, subColor;
  const _BigRing({
    required this.progress,
    required this.accent,
    required this.textColor,
    required this.subColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) * 0.38;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = accent.withOpacity(0.1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14,
    );
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round,
      );
    }
    final tp = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: '${(progress * 100).round()}%\n',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          TextSpan(
            text: 'Monthly Rate',
            style: TextStyle(fontSize: 13, color: subColor),
          ),
        ],
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_BigRing o) =>
      o.progress != progress || o.accent != accent;
}

// ── HELPERS ──────────────────────────────────────────────────────
PageRoute _fadeRoute(Widget p) => PageRouteBuilder(
  pageBuilder: (_, __, ___) => p,
  transitionsBuilder: (_, anim, __, child) => FadeTransition(
    opacity: CurvedAnimation(parent: anim, curve: Curves.easeInOut),
    child: child,
  ),
  transitionDuration: const Duration(milliseconds: 500),
);

PageRoute _slideUpRoute(Widget p) => PageRouteBuilder(
  pageBuilder: (_, __, ___) => p,
  transitionsBuilder: (_, anim, __, child) => SlideTransition(
    position: Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
    child: child,
  ),
  transitionDuration: const Duration(milliseconds: 400),
);

PageRoute _slideRightRoute(Widget p) => PageRouteBuilder(
  pageBuilder: (_, __, ___) => p,
  transitionsBuilder: (_, anim, __, child) => SlideTransition(
    position: Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
    child: child,
  ),
  transitionDuration: const Duration(milliseconds: 300),
);

AppBar _appBar(BuildContext ctx, String title) => AppBar(
  backgroundColor: HabifyTheme().bg(HabifyTheme().isDarkContext(ctx)),
  elevation: 0,
  centerTitle: true,
  title: Text(
    title,
    style: TextStyle(
      color: HabifyTheme().textPri(HabifyTheme().isDarkContext(ctx)),
      fontWeight: FontWeight.w700,
      fontSize: 17,
    ),
  ),
  leading: GestureDetector(
    onTap: () {
      SoundEngine().nav();
      Navigator.pop(ctx);
    },
    child: Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: HabifyTheme()
            .surface(HabifyTheme().isDarkContext(ctx))
            .withOpacity(0.8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: HabifyTheme().glassBorder(HabifyTheme().isDarkContext(ctx)),
        ),
      ),
      child: Icon(
        Icons.arrow_back_ios_new_rounded,
        color: HabifyTheme().textSec(HabifyTheme().isDarkContext(ctx)),
        size: 16,
      ),
    ),
  ),
);
