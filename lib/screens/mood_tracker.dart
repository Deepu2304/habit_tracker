import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui';
import '../theme.dart';

class MoodTrackerPage extends StatefulWidget {
  const MoodTrackerPage({super.key});
  @override
  State<MoodTrackerPage> createState() => _MoodTrackerPageState();
}

class _MoodTrackerPageState extends State<MoodTrackerPage>
    with TickerProviderStateMixin {
  String? _selectedMood;
  late AnimationController _entranceCtrl;
  late AnimationController _floatCtrl;
  late AnimationController _bgCtrl;
  late List<AnimationController> _moodCtrls;
  final _noteCtrl = TextEditingController();
  bool _showNote = false;

  static const _moods = [
    {
      'id': 'awful',
      'label': 'Awful',
      'emoji': '😵',
      'color': Color(0xFFCD6B6B),
      'note': 'That\'s really rough. Want to write about it?',
    },
    {
      'id': 'bad',
      'label': 'Bad',
      'emoji': '😔',
      'color': Color(0xFF9B7FC7),
      'note': 'Sorry you\'re feeling this way.',
    },
    {
      'id': 'poor',
      'label': 'Poor',
      'emoji': '😟',
      'color': Color(0xFF6B8FCD),
      'note': 'Things will get better.',
    },
    {
      'id': 'neutral',
      'label': 'Neutral',
      'emoji': '😐',
      'color': Color(0xFF6BB5CD),
      'note': 'A steady day. That\'s okay.',
    },
    {
      'id': 'good',
      'label': 'Good',
      'emoji': '🙂',
      'color': Color(0xFF6BCD9B),
      'note': 'Nice! Keep that energy going.',
    },
    {
      'id': 'great',
      'label': 'Great',
      'emoji': '😊',
      'color': Color(0xFFCDB96B),
      'note': 'Love to hear it! What made today great?',
    },
    {
      'id': 'excellent',
      'label': 'Excellent',
      'emoji': '🤩',
      'color': Color(0xFFCD8B6B),
      'note': 'Incredible! You\'re on fire today!',
    },
  ];

  // Circular layout positions (like your reference)
  static const _positions = [
    Offset(0.5, 0.12), // top center       — Excellent
    Offset(0.82, 0.3), // top right        — Great
    Offset(0.82, 0.62), // bottom right     — Good
    Offset(0.5, 0.75), // bottom center    — Neutral
    Offset(0.18, 0.62), // bottom left      — Poor
    Offset(0.18, 0.3), // top left         — Bad
    Offset(0.5, 0.44), // center           — Awful (special)
  ];

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _moodCtrls = List.generate(
      _moods.length,
      (i) => AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 400 + i * 60),
      ),
    );

    // Stagger entrance
    Future.delayed(const Duration(milliseconds: 100), () {
      _entranceCtrl.forward();
      for (int i = 0; i < _moodCtrls.length; i++) {
        Future.delayed(Duration(milliseconds: i * 80), () {
          if (mounted) _moodCtrls[i].forward();
        });
      }
    });
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _floatCtrl.dispose();
    _bgCtrl.dispose();
    for (final c in _moodCtrls) {
      c.dispose();
    }
    _noteCtrl.dispose();
    super.dispose();
  }

  void _selectMood(String id) {
    SoundEngine().tap();
    setState(() {
      _selectedMood = id;
      _showNote = true;
    });
    _bgCtrl.forward(from: 0);
  }

  Color get _bgColor {
    if (_selectedMood == null) return const Color(0xFFEEF2F5);
    final mood = _moods.firstWhere((m) => m['id'] == _selectedMood);
    return (mood['color'] as Color).withOpacity(0.15);
  }

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    final size = MediaQuery.of(context).size;

    if (_showNote) return _buildNoteScreen(dark, th);

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        color: dark ? const Color(0xFF0F1117) : _bgColor,
        child: SafeArea(
          child: Stack(
            children: [
              // Floating background bubbles
              ...List.generate(
                6,
                (i) => AnimatedBuilder(
                  animation: _floatCtrl,
                  builder: (_, __) {
                    final rng = math.Random(i * 13);
                    final x = rng.nextDouble() * size.width;
                    final y = rng.nextDouble() * size.height * 0.8;
                    final off =
                        math.sin(_floatCtrl.value * math.pi * 2 + i) * 8;
                    return Positioned(
                      left: x,
                      top: y + off,
                      child: Container(
                        width: 8 + rng.nextDouble() * 16,
                        height: 8 + rng.nextDouble() * 16,
                        decoration: BoxDecoration(
                          color: accent.withOpacity(
                            0.06 + rng.nextDouble() * 0.06,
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
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withOpacity(0.4),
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
                              _formatDate(DateTime.now()),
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

                  // Question
                  Padding(
                    padding: const EdgeInsets.only(top: 32, bottom: 16),
                    child: FadeTransition(
                      opacity: _entranceCtrl,
                      child: Text(
                        'How you feel now?',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: th.textPri(dark),
                          shadows: [
                            Shadow(
                              color: accent.withOpacity(0.2),
                              blurRadius: 12,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Mood orbs in circular layout
                  Expanded(
                    child: Stack(
                      children: [
                        // Center label when hovering
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(height: 80),
                              Text(
                                '',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: th.textSec(dark),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Mood orbs
                        ...List.generate(_moods.length, (i) {
                          final mood = _moods[i];
                          final pos = _positions[i];
                          return AnimatedBuilder(
                            animation: Listenable.merge([
                              _moodCtrls[i],
                              _floatCtrl,
                            ]),
                            builder: (_, __) {
                              final entrance = CurvedAnimation(
                                parent: _moodCtrls[i],
                                curve: Curves.elasticOut,
                              ).value;
                              final float =
                                  math.sin(
                                    _floatCtrl.value * math.pi * 2 + i * 0.8,
                                  ) *
                                  4;
                              final isCenter = i == 6;
                              final size2 = isCenter ? 90.0 : 80.0;

                              return Positioned(
                                left: pos.dx * size.width - size2 / 2,
                                top: pos.dy * (size.height * 0.55) + float,
                                child: Transform.scale(
                                  scale: entrance,
                                  child: _MoodOrb(
                                    mood: mood,
                                    size: size2,
                                    isCenter: isCenter,
                                    dark: dark,
                                    onTap: () =>
                                        _selectMood(mood['id'] as String),
                                  ),
                                ),
                              );
                            },
                          );
                        }),
                      ],
                    ),
                  ),

                  // Close button
                  Padding(
                    padding: const EdgeInsets.only(bottom: 32),
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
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
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoteScreen(bool dark, HabifyTheme th) {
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
                          color: Colors.white.withOpacity(0.2),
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
                          _formatDate(DateTime.now()),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: th.textSec(dark),
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        SoundEngine().complete();
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: col,
                          borderRadius: BorderRadius.circular(20),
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

              // Selected mood card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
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
                          color: Colors.white.withOpacity(0.4),
                        ),
                      ),
                      child: Column(
                        children: [
                          // Animated mood orb
                          _AnimatedMoodOrb(
                            emoji: mood['emoji'] as String,
                            color: col,
                            size: 90,
                          ),
                          const SizedBox(height: 12),
                          // Mood label with brushstroke effect
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                height: 8,
                                width: 140,
                                decoration: BoxDecoration(
                                  color: col.withOpacity(0.25),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              Text(
                                mood['label'] as String,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: th.textPri(dark),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Note input
                          GestureDetector(
                            onTap: () {},
                            child: Container(
                              width: double.infinity,
                              constraints: const BoxConstraints(minHeight: 60),
                              child: TextField(
                                controller: _noteCtrl,
                                maxLines: null,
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
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const Spacer(),

              // Add reason button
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
                          color: Colors.white.withOpacity(dark ? 0.08 : 0.6),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.4),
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
                      onTap: () {
                        SoundEngine().complete();
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: col,
                          borderRadius: BorderRadius.circular(20),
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
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}';
}

// ── Animated Mood Orb ────────────────────────────────────────────
class _MoodOrb extends StatefulWidget {
  final Map<String, dynamic> mood;
  final double size;
  final bool isCenter, dark;
  final VoidCallback onTap;
  const _MoodOrb({
    required this.mood,
    required this.size,
    required this.isCenter,
    required this.dark,
    required this.onTap,
  });
  @override
  State<_MoodOrb> createState() => _MoodOrbState();
}

class _MoodOrbState extends State<_MoodOrb>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressCtrl;
  late Animation<double> _pressAnim;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _pressAnim = Tween<double>(
      begin: 1.0,
      end: 0.9,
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
        scale: _pressAnim,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Orb
            Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.3, -0.3),
                  radius: 0.8,
                  colors: [col.withOpacity(0.9), col, col.withOpacity(0.7)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: col.withOpacity(0.35),
                    blurRadius: 16,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: Colors.white.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(-4, -4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Gloss highlight
                  Positioned(
                    top: widget.size * 0.1,
                    left: widget.size * 0.2,
                    child: Container(
                      width: widget.size * 0.35,
                      height: widget.size * 0.2,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(widget.size),
                      ),
                    ),
                  ),
                  // Emoji face
                  Center(
                    child: Text(
                      widget.mood['emoji'] as String,
                      style: TextStyle(fontSize: widget.size * 0.42),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            // Label
            Text(
              widget.mood['label'] as String,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: widget.dark ? Colors.white70 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Animated orb for note screen ─────────────────────────────────
class _AnimatedMoodOrb extends StatefulWidget {
  final String emoji;
  final Color color;
  final double size;
  const _AnimatedMoodOrb({
    required this.emoji,
    required this.color,
    required this.size,
  });
  @override
  State<_AnimatedMoodOrb> createState() => _AnimatedMoodOrbState();
}

class _AnimatedMoodOrbState extends State<_AnimatedMoodOrb>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _bounce;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _bounce = Tween<double>(
      begin: -6,
      end: 6,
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
      animation: _bounce,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, _bounce.value),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: const Alignment(-0.3, -0.3),
              radius: 0.8,
              colors: [
                widget.color.withOpacity(0.9),
                widget.color,
                widget.color.withOpacity(0.7),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.4),
                blurRadius: 20,
                spreadRadius: 3,
                offset: Offset(0, 4 + _bounce.value * 0.3),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: widget.size * 0.1,
                left: widget.size * 0.2,
                child: Container(
                  width: widget.size * 0.35,
                  height: widget.size * 0.18,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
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
    );
  }
}

// Need this for SoundEngine access
