import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui';
import '../theme.dart';
import '../storage.dart';

class MoodTrackerPage extends StatefulWidget {
  const MoodTrackerPage({super.key});
  @override
  State<MoodTrackerPage> createState() => _MoodTrackerPageState();
}

class _MoodTrackerPageState extends State<MoodTrackerPage>
    with TickerProviderStateMixin {
  String? _selectedMood;
  bool _showNote = false;
  final _noteCtrl = TextEditingController();

  late AnimationController _entranceCtrl;
  late AnimationController _floatCtrl;
  late List<AnimationController> _orbCtrls;

  static const _moods = [
    {
      'id': 'excellent',
      'label': 'Excellent',
      'emoji': '🤩',
      'color': Color(0xFFFF9500),
    },
    {
      'id': 'great',
      'label': 'Great',
      'emoji': '😊',
      'color': Color(0xFFCDB96B),
    },
    {'id': 'good', 'label': 'Good', 'emoji': '🙂', 'color': Color(0xFF6BCD9B)},
    {
      'id': 'neutral',
      'label': 'Neutral',
      'emoji': '😐',
      'color': Color(0xFF6BB5CD),
    },
    {'id': 'poor', 'label': 'Poor', 'emoji': '😟', 'color': Color(0xFF6B8FCD)},
    {'id': 'bad', 'label': 'Bad', 'emoji': '😔', 'color': Color(0xFF9B7FC7)},
    {
      'id': 'awful',
      'label': 'Awful',
      'emoji': '😵',
      'color': Color(0xFFCD6B6B),
    },
  ];

  // Circular layout positions (fraction of screen)
  static List<Offset> _positions(double w, double h) {
    const cx = 0.5;
    const cy = 0.44;
    const r = 0.31;
    return [
      Offset(cx, cy - r), // top — Excellent
      Offset(cx + r * 0.87, cy - r * 0.5), // top-right — Great
      Offset(cx + r * 0.87, cy + r * 0.5), // bot-right — Good
      Offset(cx, cy + r), // bottom — Neutral
      Offset(cx - r * 0.87, cy + r * 0.5), // bot-left — Poor
      Offset(cx - r * 0.87, cy - r * 0.5), // top-left — Bad
      Offset(cx, cy), // center — Awful
    ];
  }

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _orbCtrls = List.generate(
      7,
      (i) => AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 500 + i * 50),
      ),
    );
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      _entranceCtrl.forward();
      for (int i = 0; i < _orbCtrls.length; i++) {
        Future.delayed(Duration(milliseconds: i * 70), () {
          if (mounted) _orbCtrls[i].forward();
        });
      }
    });
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _floatCtrl.dispose();
    for (final c in _orbCtrls) c.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _pick(String id) {
    SoundEngine().tap();
    setState(() {
      _selectedMood = id;
      _showNote = true;
    });
  }

  Color get _bgColor {
    if (_selectedMood == null) return const Color(0xFFEEF2F5);
    final mood = _moods.firstWhere((m) => m['id'] == _selectedMood);
    return (mood['color'] as Color).withOpacity(0.12);
  }

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    if (_showNote) return _noteScreen(dark, th);
    return _orbScreen(dark, th);
  }

  // ── Orb selection screen ──────────────────────────────────────
  Widget _orbScreen(bool dark, HabifyTheme th) {
    final size = MediaQuery.of(context).size;
    final pos = _positions(size.width, size.height);
    final accent = HabifyTheme().accent;

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        color: dark ? const Color(0xFF0F1117) : _bgColor,
        child: SafeArea(
          child: Stack(
            children: [
              // Floating background particles
              ...List.generate(
                8,
                (i) => AnimatedBuilder(
                  animation: _floatCtrl,
                  builder: (_, __) {
                    final rng = math.Random(i * 17);
                    final x = rng.nextDouble() * size.width;
                    final y = rng.nextDouble() * size.height * 0.85;
                    final off =
                        math.sin(_floatCtrl.value * math.pi * 2 + i) * 10;
                    return Positioned(
                      left: x,
                      top: y + off,
                      child: Container(
                        width: 6 + rng.nextDouble() * 14,
                        height: 6 + rng.nextDouble() * 14,
                        decoration: BoxDecoration(
                          color: accent.withOpacity(
                            0.04 + rng.nextDouble() * 0.06,
                          ),
                          shape: BoxShape.circle,
                        ),
                      ),
                    );
                  },
                ),
              ),

              Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: FadeTransition(
                      opacity: _entranceCtrl,
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.18),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.3),
                                ),
                              ),
                              child: Icon(
                                Icons.close_rounded,
                                color: th.textSec(dark),
                                size: 18,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                _fmtDate(DateTime.now()),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: th.textSec(dark),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 36),
                        ],
                      ),
                    ),
                  ),

                  // Title
                  Padding(
                    padding: const EdgeInsets.only(top: 28),
                    child: SlideTransition(
                      position:
                          Tween<Offset>(
                            begin: const Offset(0, -0.5),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: _entranceCtrl,
                              curve: Curves.easeOutCubic,
                            ),
                          ),
                      child: FadeTransition(
                        opacity: _entranceCtrl,
                        child: Text(
                          'How you feel now?',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: th.textPri(dark),
                            shadows: [
                              Shadow(
                                color: accent.withOpacity(0.18),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Orb layout
                  Expanded(
                    child: Stack(
                      children: List.generate(_moods.length, (i) {
                        final mood = _moods[i];
                        final p = pos[i];
                        final isCenter = i == 6;
                        final orbSize = isCenter ? 88.0 : 76.0;
                        return AnimatedBuilder(
                          animation: Listenable.merge([
                            _orbCtrls[i],
                            _floatCtrl,
                          ]),
                          builder: (_, __) {
                            final ent = CurvedAnimation(
                              parent: _orbCtrls[i],
                              curve: Curves.elasticOut,
                            ).value;
                            final float =
                                math.sin(
                                  _floatCtrl.value * math.pi * 2 + i * 0.9,
                                ) *
                                5;
                            return Positioned(
                              left: p.dx * size.width - orbSize / 2,
                              top: p.dy * size.height * 0.72 + float,
                              child: Transform.scale(
                                scale: ent,
                                child: _OrbWidget(
                                  mood: mood,
                                  size: orbSize,
                                  dark: dark,
                                  onTap: () => _pick(mood['id'] as String),
                                ),
                              ),
                            );
                          },
                        );
                      }),
                    ),
                  ),

                  // Close
                  Padding(
                    padding: const EdgeInsets.only(bottom: 28),
                    child: FadeTransition(
                      opacity: _entranceCtrl,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.28),
                            ),
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            color: th.textSec(dark),
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Note screen ───────────────────────────────────────────────
  Widget _noteScreen(bool dark, HabifyTheme th) {
    final mood = _moods.firstWhere((m) => m['id'] == _selectedMood);
    final col = mood['color'] as Color;

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        color: dark ? const Color(0xFF0F1117) : col.withOpacity(0.08),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _showNote = false),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.28),
                          ),
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          color: th.textSec(dark),
                          size: 18,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          _fmtDate(DateTime.now()),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: th.textSec(dark),
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _saveMood,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: col,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: col.withOpacity(0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Text(
                          'Save',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Mood card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.8, end: 1.0),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.elasticOut,
                  builder: (_, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(dark ? 0.05 : 0.7),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.35),
                          ),
                        ),
                        child: Column(
                          children: [
                            _BouncingOrb(
                              emoji: mood['emoji'] as String,
                              color: col,
                              size: 90,
                            ),
                            const SizedBox(height: 14),
                            // Brushstroke label
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  height: 8,
                                  width: 150,
                                  decoration: BoxDecoration(
                                    color: col.withOpacity(0.22),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                Text(
                                  mood['label'] as String,
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: th.textPri(dark),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            TextField(
                              controller: _noteCtrl,
                              maxLines: null,
                              minLines: 2,
                              style: TextStyle(
                                fontSize: 15,
                                color: th.textPri(dark),
                                height: 1.5,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Tap to write a note',
                                hintStyle: TextStyle(
                                  color: th.textSec(dark),
                                  fontSize: 15,
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const Spacer(),

              // Bottom actions
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        SoundEngine().tap();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(dark ? 0.08 : 0.55),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.35),
                          ),
                        ),
                        child: Text(
                          'Add reason',
                          style: TextStyle(
                            fontSize: 13,
                            color: th.textSec(dark),
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                            decorationColor: th.textSec(dark),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: _saveMood,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: col,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: col.withOpacity(0.38),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Text(
                          'Save',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveMood() {
    SoundEngine().complete();
    if (_selectedMood != null) {
      HabifyStorage().saveMoodLog(
        _selectedMood!,
        _noteCtrl.text,
        DateTime.now(),
      );
    }
    Navigator.pop(context);
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}';
}

// ── Orb Widget ────────────────────────────────────────────────────
class _OrbWidget extends StatefulWidget {
  final Map<String, dynamic> mood;
  final double size;
  final bool dark;
  final VoidCallback onTap;
  const _OrbWidget({
    required this.mood,
    required this.size,
    required this.dark,
    required this.onTap,
  });
  @override
  State<_OrbWidget> createState() => _OrbWidgetState();
}

class _OrbWidgetState extends State<_OrbWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressCtrl;
  late Animation<double> _press;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _press = Tween<double>(
      begin: 1.0,
      end: 0.88,
    ).animate(CurvedAnimation(parent: _pressCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final col = widget.mood['color'] as Color;
    return GestureDetector(
      onTapDown: (_) => _pressCtrl.forward(),
      onTapUp: (_) {
        _pressCtrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _pressCtrl.reverse(),
      child: ScaleTransition(
        scale: _press,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.3, -0.35),
                  radius: 0.75,
                  colors: [
                    Color.lerp(col, Colors.white, 0.35)!,
                    col,
                    Color.lerp(col, Colors.black, 0.15)!,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: col.withOpacity(0.38),
                    blurRadius: 14,
                    spreadRadius: 1,
                    offset: const Offset(0, 5),
                  ),
                  BoxShadow(
                    color: Colors.white.withOpacity(0.25),
                    blurRadius: 6,
                    offset: const Offset(-3, -3),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Top gloss
                  Positioned(
                    top: widget.size * 0.1,
                    left: widget.size * 0.22,
                    child: Container(
                      width: widget.size * 0.32,
                      height: widget.size * 0.16,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.35),
                        borderRadius: BorderRadius.circular(widget.size),
                      ),
                    ),
                  ),
                  // Bottom gloss
                  Positioned(
                    bottom: widget.size * 0.12,
                    right: widget.size * 0.18,
                    child: Container(
                      width: widget.size * 0.16,
                      height: widget.size * 0.08,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(widget.size),
                      ),
                    ),
                  ),
                  // Emoji
                  Center(
                    child: Text(
                      widget.mood['emoji'] as String,
                      style: TextStyle(fontSize: widget.size * 0.44),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.mood['label'] as String,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: widget.dark ? Colors.white70 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Bouncing Orb ──────────────────────────────────────────────────
class _BouncingOrb extends StatefulWidget {
  final String emoji;
  final Color color;
  final double size;
  const _BouncingOrb({
    required this.emoji,
    required this.color,
    required this.size,
  });
  @override
  State<_BouncingOrb> createState() => _BouncingOrbState();
}

class _BouncingOrbState extends State<_BouncingOrb>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _bounce;
  late Animation<double> _shadow;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _bounce = Tween<double>(
      begin: -8,
      end: 8,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _shadow = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.translate(
            offset: Offset(0, _bounce.value),
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.3, -0.35),
                  radius: 0.75,
                  colors: [
                    Color.lerp(widget.color, Colors.white, 0.35)!,
                    widget.color,
                    Color.lerp(widget.color, Colors.black, 0.15)!,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(0.4),
                    blurRadius: 20 * _shadow.value,
                    spreadRadius: 2 * _shadow.value,
                    offset: Offset(0, 6 - _bounce.value * 0.3),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: widget.size * 0.1,
                    left: widget.size * 0.22,
                    child: Container(
                      width: widget.size * 0.32,
                      height: widget.size * 0.16,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.35),
                        borderRadius: BorderRadius.circular(widget.size),
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      widget.emoji,
                      style: TextStyle(fontSize: widget.size * 0.44),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Floor shadow
          AnimatedContainer(
            duration: const Duration(milliseconds: 50),
            width: widget.size * 0.5 * _shadow.value,
            height: 6,
            decoration: BoxDecoration(
              color: widget.color.withOpacity(0.15 * _shadow.value),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}
