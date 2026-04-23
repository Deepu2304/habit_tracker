import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'dart:ui';
import 'dart:math' as math;
import '../theme.dart';
import '../storage.dart';
import '../widgets/glass_widgets.dart';
import 'add_habit.dart';
import 'mood_tracker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late ConfettiController _confettiCtrl;
  late AnimationController _headerCtrl;
  late AnimationController _listCtrl;

  String _statusFilter = 'All';
  String _timeFilter = 'All';

  final List<Map<String, dynamic>> _habits = [
    {
      'name': 'Drink 2.5L water',
      'type': 'water',
      'progress': 0.0,
      'done': false,
      'streak': 3,
      'emoji': '💧',
      'color': const Color(0xFF45B7D1),
      'goal': 2.5,
      'unit': 'L',
      'time': 'Morning',
      'locked': 0.0,
    },
    {
      'name': 'Exercise 30 min',
      'type': 'exercise',
      'progress': 0.0,
      'done': false,
      'streak': 7,
      'emoji': '🏃',
      'color': const Color(0xFF52C9A0),
      'goal': 30.0,
      'unit': 'min',
      'time': 'Morning',
      'locked': 0.0,
    },
    {
      'name': 'Read 20 minutes',
      'type': 'time',
      'progress': 0.0,
      'done': false,
      'streak': 1,
      'emoji': '📚',
      'color': const Color(0xFFB19CD9),
      'goal': 20.0,
      'unit': 'min',
      'time': 'Afternoon',
      'locked': 0.0,
    },
    {
      'name': 'Meditate 10 min',
      'type': 'time',
      'progress': 0.0,
      'done': false,
      'streak': 5,
      'emoji': '🧘',
      'color': const Color(0xFFFFB347),
      'goal': 10.0,
      'unit': 'min',
      'time': 'Evening',
      'locked': 0.0,
    },
    {
      'name': 'Sleep by 11 PM',
      'type': 'binary',
      'progress': 0.0,
      'done': false,
      'streak': 2,
      'emoji': '🌙',
      'color': const Color(0xFF7C5CFC),
      'goal': 1.0,
      'unit': 'done',
      'time': 'Evening',
      'locked': 0.0,
    },
  ];

  final _weekDays = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 2));
    _headerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _listCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _loadHabits();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        _headerCtrl.forward();
        Future.delayed(const Duration(milliseconds: 250), () {
          if (mounted) _listCtrl.forward();
        });
      }
    });
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    _headerCtrl.dispose();
    _listCtrl.dispose();
    super.dispose();
  }

  void _loadHabits() {
    final saved = HabifyStorage().loadHabits();
    if (saved.isNotEmpty) {
      setState(() {
        _habits.clear();
        _habits.addAll(saved);
      });
    }
  }

  void _saveHabits() => HabifyStorage().saveHabits(_habits);

  List<Map<String, dynamic>> get _filtered => _habits.where((h) {
    if (h['hidden'] == true) return false;
    if (_statusFilter == 'Met' && h['done'] == false) return false;
    if (_statusFilter == 'Unmet' && h['done'] == true) return false;
    if (_timeFilter != 'All' &&
        _timeFilter != 'Now' &&
        h['time'] != _timeFilter)
      return false;
    return true;
  }).toList();

  void _onDrag(int filteredIdx, double dx, double w, double velocity) {
    final habit = _filtered[filteredIdx];
    final i = _habits.indexOf(habit);
    if (i < 0) return;
    final locked = (_habits[i]['locked'] as num?)?.toDouble() ?? 0.0;
    final prog = (dx / w).clamp(locked, 1.0);
    final wasDone = _habits[i]['done'] as bool;
    setState(() => _habits[i]['progress'] = prog);
    if (!wasDone && (velocity > 800 || prog >= 0.98)) {
      setState(() {
        _habits[i]['done'] = true;
        _habits[i]['progress'] = 1.0;
        _habits[i]['locked'] = 1.0;
      });
      SoundEngine().complete();
      _confettiCtrl.play();
      _saveHabits();
    }
  }

  void _saveCheckpoint(int filteredIdx) {
    final habit = _filtered[filteredIdx];
    final i = _habits.indexOf(habit);
    if (i < 0) return;
    final prog = (_habits[i]['progress'] as num).toDouble();
    setState(() => _habits[i]['locked'] = prog);
    _saveHabits();
  }

  void _skipHabit(int origIdx) {
    setState(() {
      _habits[origIdx]['done'] = true;
      _habits[origIdx]['progress'] = 1.0;
      _habits[origIdx]['skipped'] = true;
    });
    SoundEngine().tap();
    _saveHabits();
  }

  void _hideHabit(int origIdx) {
    setState(() => _habits[origIdx]['hidden'] = true);
    SoundEngine().tap();
    _saveHabits();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_habits[origIdx]['name']} hidden for today'),
        backgroundColor: HabifyTheme().accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () {
            setState(() => _habits[origIdx]['hidden'] = false);
            _saveHabits();
          },
        ),
      ),
    );
  }

  void _updateHabit(int origIdx, double progress, bool done) {
    setState(() {
      _habits[origIdx]['progress'] = progress;
      _habits[origIdx]['done'] = done;
      final locked = (_habits[origIdx]['locked'] as num?)?.toDouble() ?? 0.0;
      if (progress > locked) _habits[origIdx]['locked'] = progress;
    });
    if (done) _confettiCtrl.play();
    _saveHabits();
  }

  String _progressLabel(Map h) {
    final p = (h['progress'] as num).toDouble();
    final goal = (h['goal'] as num).toDouble();
    final unit = h['unit'] as String;
    if (unit == 'done') return (h['done'] as bool) ? 'Done ✓' : '0/1';
    final val = p * goal;
    return '${unit == 'L' ? val.toStringAsFixed(1) : val.toStringAsFixed(0)}/$goal$unit';
  }

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    final now = DateTime.now();
    final done = _habits.where((h) => h['done'] == true).length;
    final total = _habits.length;
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: th.bg(dark),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // ── Header ──────────────────────────────────────────
                FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _headerCtrl,
                    curve: Curves.easeOut,
                  ),
                  child: SlideTransition(
                    position:
                        Tween<Offset>(
                          begin: const Offset(0, -0.3),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: _headerCtrl,
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Today',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  color: th.textPri(dark),
                                  letterSpacing: -0.5,
                                ),
                              ),
                              Text(
                                _formatDate(now),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: th.textSec(dark),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          // Mini progress ring
                          SizedBox(
                            width: 46,
                            height: 46,
                            child: CustomPaint(
                              painter: _MiniRing(
                                progress: total > 0 ? done / total : 0,
                                color: accent,
                              ),
                              child: Center(
                                child: Text(
                                  '$done/$total',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: accent,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          GlassBox(
                            child: const Text(
                              '😊',
                              style: TextStyle(fontSize: 20),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ── Week strip ───────────────────────────────────────
                FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _headerCtrl,
                    curve: Curves.easeOut,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(7, (i) {
                        final day = now.subtract(
                          Duration(days: now.weekday - 1 - i),
                        );
                        final isToday =
                            day.day == now.day && day.month == now.month;
                        return TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: Duration(milliseconds: 300 + i * 50),
                          curve: Curves.easeOutBack,
                          builder: (_, v, child) =>
                              Transform.scale(scale: v, child: child),
                          child: Column(
                            children: [
                              Text(
                                _weekDays[i],
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isToday ? accent : th.textSec(dark),
                                  fontWeight: isToday
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 5),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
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
                                    width: isToday ? 2.0 : 1.0,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    '${day.day}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: isToday
                                          ? accent
                                          : th.textSec(dark),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // ── Filters ──────────────────────────────────────────
                FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _headerCtrl,
                    curve: Curves.easeOut,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Status ',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: th.textSec(dark),
                              ),
                            ),
                            const SizedBox(width: 6),
                            ...['All', 'Unmet', 'Met'].map(
                              (s) => Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: HabifyFilterChip(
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
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            Text(
                              'Time   ',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: th.textSec(dark),
                              ),
                            ),
                            const SizedBox(width: 6),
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
                                              child: HabifyFilterChip(
                                                label: s,
                                                active: _timeFilter == s,
                                                accent: accent,
                                                onTap: () {
                                                  SoundEngine().tap();
                                                  setState(
                                                    () => _timeFilter = s,
                                                  );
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
                ),

                const SizedBox(height: 10),

                // ── Habit list ───────────────────────────────────────
                Expanded(
                  child: filtered.isEmpty
                      ? _emptyState(dark, th, done, total)
                      : AnimatedBuilder(
                          animation: _listCtrl,
                          builder: (_, __) => ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: filtered.length,
                            itemBuilder: (ctx, i) {
                              final delay = (i * 0.12).clamp(0.0, 0.6);
                              final itemCurve = CurvedAnimation(
                                parent: _listCtrl,
                                curve: Interval(
                                  delay,
                                  (delay + 0.5).clamp(0.0, 1.0),
                                  curve: Curves.easeOutCubic,
                                ),
                              );
                              final habit = filtered[i];
                              final origIdx = _habits.indexOf(habit);
                              return FadeTransition(
                                opacity: itemCurve,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 0.3),
                                    end: Offset.zero,
                                  ).animate(itemCurve),
                                  child: _HabitCard(
                                    habit: habit,
                                    label: _progressLabel(habit),
                                    onDrag: (dx, w, vel) =>
                                        _onDrag(i, dx, w, vel),
                                    onRelease: (_) => _saveCheckpoint(i),
                                    onSkip: () => _skipHabit(origIdx),
                                    onHide: () => _hideHabit(origIdx),
                                    onTap: () {
                                      SoundEngine().tap();
                                      Navigator.push(
                                        context,
                                        PageRouteBuilder(
                                          pageBuilder: (_, __, ___) =>
                                              HabitDetailPage(
                                                habit: habit,
                                                onUpdate: (p, d) =>
                                                    _updateHabit(origIdx, p, d),
                                              ),
                                          transitionsBuilder:
                                              (
                                                _,
                                                a,
                                                __,
                                                child,
                                              ) => SlideTransition(
                                                position:
                                                    Tween<Offset>(
                                                      begin: const Offset(0, 1),
                                                      end: Offset.zero,
                                                    ).animate(
                                                      CurvedAnimation(
                                                        parent: a,
                                                        curve:
                                                            Curves.easeOutCubic,
                                                      ),
                                                    ),
                                                child: child,
                                              ),
                                          transitionDuration: const Duration(
                                            milliseconds: 380,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
          ),

          // ── Confetti ──────────────────────────────────────────
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiCtrl,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              numberOfParticles: 40,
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

      floatingActionButton: FadeTransition(
        opacity: CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Mood FAB
            _MoodFAB(
              onTap: () {
                SoundEngine().tap();
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => const MoodTrackerPage(),
                    transitionsBuilder: (_, anim, __, child) => FadeTransition(
                      opacity: CurvedAnimation(
                        parent: anim,
                        curve: Curves.easeOut,
                      ),
                      child: child,
                    ),
                    transitionDuration: const Duration(milliseconds: 400),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            // Add FAB
            FloatingActionButton(
              heroTag: 'add',
              onPressed: () {
                SoundEngine().tap();
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => AddHabitPage(
                      onSave: (h) {
                        setState(() => _habits.add(h));
                        _saveHabits();
                      },
                    ),
                    transitionsBuilder: (_, anim, __, child) => SlideTransition(
                      position:
                          Tween<Offset>(
                            begin: const Offset(0, 1),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: anim,
                              curve: Curves.easeOutCubic,
                            ),
                          ),
                      child: child,
                    ),
                    transitionDuration: const Duration(milliseconds: 380),
                  ),
                );
              },
              backgroundColor: accent,
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(bool dark, HabifyTheme th, int done, int total) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 600),
          curve: Curves.elasticOut,
          builder: (_, v, __) => Transform.scale(
            scale: v,
            child: const Text('🎉', style: TextStyle(fontSize: 56)),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          _statusFilter == 'Unmet' && done == total
              ? 'All habits complete! 🎉'
              : 'No habits for this filter',
          style: TextStyle(
            fontSize: 16,
            color: th.textSec(dark),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );

  String _formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return '${days[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}';
  }
}

// ── Mood FAB ─────────────────────────────────────────────────────
class _MoodFAB extends StatefulWidget {
  final VoidCallback onTap;
  const _MoodFAB({required this.onTap});
  @override
  State<_MoodFAB> createState() => _MoodFABState();
}

class _MoodFABState extends State<_MoodFAB>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _s;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _s = Tween<double>(
      begin: 1.0,
      end: 0.88,
    ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _c.forward(),
      onTapUp: (_) {
        _c.reverse();
        widget.onTap();
      },
      onTapCancel: () => _c.reverse(),
      child: ScaleTransition(
        scale: _s,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFFFB347).withOpacity(0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFB347).withOpacity(0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Center(
                child: Text('😊', style: TextStyle(fontSize: 20)),
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFFFB347).withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Mood',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFFFB347),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Mini Ring Painter ─────────────────────────────────────────────
class _MiniRing extends CustomPainter {
  final double progress;
  final Color color;
  const _MiniRing({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 3;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = color.withOpacity(0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_MiniRing o) => o.progress != progress;
}

// ════════════════════════════════════════════════════════════════
// HABIT CARD
// ════════════════════════════════════════════════════════════════
class _HabitCard extends StatefulWidget {
  final Map<String, dynamic> habit;
  final String label;
  final VoidCallback onTap;
  final Function(double dx, double w, double velocity) onDrag;
  final Function(double progress) onRelease;
  final VoidCallback onSkip;
  final VoidCallback onHide;
  const _HabitCard({
    required this.habit,
    required this.label,
    required this.onTap,
    required this.onDrag,
    required this.onRelease,
    required this.onSkip,
    required this.onHide,
  });
  @override
  State<_HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<_HabitCard>
    with SingleTickerProviderStateMixin {
  double _lockedProgress = 0;
  bool _isDragging = false;
  double _dragTotalDx = 0;
  double _swipeOffset = 0;
  bool _actionsVisible = false;

  late AnimationController _glowCtrl;
  late Animation<double> _glowAnim;

  static const double _actionWidth = 268.0;

  @override
  void initState() {
    super.initState();
    _lockedProgress = (widget.habit['locked'] as num?)?.toDouble() ?? 0.0;
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _glowAnim = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(_HabitCard old) {
    super.didUpdateWidget(old);
    _lockedProgress = (widget.habit['locked'] as num?)?.toDouble() ?? 0.0;
    if (widget.habit['done'] == true && old.habit['done'] == false) {
      _glowCtrl.forward(from: 0);
    }
    if (widget.habit['done'] == false && old.habit['done'] == true) {
      _glowCtrl.reset();
    }
  }

  // Smooth close animation without a second controller
  void _animateClose() {
    if (!mounted) return;
    final start = _swipeOffset;
    const steps = 8;
    for (int i = 1; i <= steps; i++) {
      Future.delayed(Duration(milliseconds: i * 18), () {
        if (mounted)
          setState(() {
            _swipeOffset = start * (1.0 - i / steps);
            if (i == steps) {
              _swipeOffset = 0;
              _actionsVisible = false;
            }
          });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.habit;
    final prog = ((h['progress'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 1.0);
    final done = h['done'] as bool? ?? false;
    final col = h['color'] as Color;
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final cardW = MediaQuery.of(context).size.width - 40.0;

    return GestureDetector(
      // Tap anywhere to close actions or open detail
      onTap: () {
        if (_actionsVisible) {
          _animateClose();
          return;
        }
        if (!_isDragging && _dragTotalDx < 8) widget.onTap();
      },
      child: SizedBox(
        height: 74,
        child: Stack(
          children: [
            // ── Action buttons ─────────────────────────────────
            Positioned.fill(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _ActionBtn(
                    icon: Icons.add_circle_outline_rounded,
                    label: 'Log',
                    color: const Color(0xFF52C9A0),
                    onTap: () {
                      _animateClose();
                      widget.onTap();
                    },
                  ),
                  _ActionBtn(
                    icon: Icons.skip_next_rounded,
                    label: 'Skip',
                    color: const Color(0xFFFFB347),
                    onTap: () {
                      _animateClose();
                      widget.onSkip();
                    },
                  ),
                  _ActionBtn(
                    icon: Icons.visibility_off_outlined,
                    label: 'Hide',
                    color: const Color(0xFF45B7D1),
                    onTap: () {
                      _animateClose();
                      widget.onHide();
                    },
                  ),
                  _ActionBtn(
                    icon: Icons.refresh_rounded,
                    label: 'Reset',
                    color: const Color(0xFFB19CD9),
                    onTap: () {
                      _animateClose();
                      setState(() => _lockedProgress = 0);
                      widget.onDrag(0, 1, 0);
                      widget.onRelease(0);
                    },
                  ),
                ],
              ),
            ),

            // ── Main card ──────────────────────────────────────
            AnimatedBuilder(
              animation: _glowAnim,
              builder: (_, __) => Transform.translate(
                offset: Offset(_swipeOffset, 0),
                child: GestureDetector(
                  onHorizontalDragStart: (d) {
                    _isDragging = true;
                    _dragTotalDx = 0;
                    SoundEngine().swipe();
                  },
                  onHorizontalDragUpdate: (d) {
                    _dragTotalDx += d.delta.dx.abs();

                    if (d.delta.dx > 0) {
                      // RIGHT — close actions or advance progress
                      if (_actionsVisible) {
                        _animateClose();
                        return;
                      }
                      if (!done) {
                        final newDx = (prog * cardW + d.delta.dx).clamp(
                          _lockedProgress * cardW,
                          cardW,
                        );
                        widget.onDrag(newDx, cardW, 0);
                      }
                    } else {
                      // LEFT — reveal actions or pull back to checkpoint
                      final atCheckpoint =
                          (prog - _lockedProgress).abs() < 0.04;
                      if (atCheckpoint && !done) {
                        final newOff = (_swipeOffset + d.delta.dx).clamp(
                          -_actionWidth,
                          0.0,
                        );
                        setState(() {
                          _swipeOffset = newOff;
                          _actionsVisible = newOff < -30;
                        });
                      } else if (!done) {
                        // Pull back toward checkpoint
                        final newDx = (prog * cardW + d.delta.dx).clamp(
                          _lockedProgress * cardW,
                          cardW,
                        );
                        widget.onDrag(newDx, cardW, 0);
                      }
                    }
                  },
                  onHorizontalDragEnd: (d) {
                    final vel = d.velocity.pixelsPerSecond.dx;

                    if (_swipeOffset < -30) {
                      // Snap open or closed
                      if (_swipeOffset < -_actionWidth / 2) {
                        setState(() {
                          _swipeOffset = -_actionWidth;
                          _actionsVisible = true;
                        });
                      } else {
                        _animateClose();
                      }
                    } else {
                      // Save checkpoint
                      widget.onRelease(prog);
                      setState(() => _lockedProgress = prog);
                      // Fast swipe complete
                      if (vel > 800) {
                        widget.onDrag(cardW, cardW, vel);
                        widget.onRelease(1.0);
                        setState(() => _lockedProgress = 1.0);
                      }
                    }

                    Future.delayed(const Duration(milliseconds: 80), () {
                      if (mounted)
                        setState(() {
                          _isDragging = false;
                          _dragTotalDx = 0;
                        });
                    });
                  },

                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          height: 62,
                          decoration: BoxDecoration(
                            color: done
                                ? col.withOpacity(0.18)
                                : th.cardBg(dark),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: done
                                  ? col.withOpacity(0.5)
                                  : th.glassBorder(dark),
                              width: done ? 1.5 : 1.0,
                            ),
                            boxShadow: done
                                ? [
                                    BoxShadow(
                                      color: col.withOpacity(
                                        0.22 * _glowAnim.value,
                                      ),
                                      blurRadius: 18,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                : [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 10,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                          ),
                          child: Stack(
                            children: [
                              // Progress fill — lighter left → darker right
                              if (prog > 0)
                                Positioned.fill(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(18),
                                    child: FractionallySizedBox(
                                      alignment: Alignment.centerLeft,
                                      widthFactor: prog,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            stops: const [0.0, 0.5, 1.0],
                                            colors: [
                                              col.withOpacity(0.08),
                                              col.withOpacity(
                                                done ? 0.30 : 0.22,
                                              ),
                                              col.withOpacity(
                                                done ? 0.56 : 0.46,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              // Content
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    // Emoji bounces on complete
                                    TweenAnimationBuilder<double>(
                                      tween: Tween(
                                        begin: 1.0,
                                        end: done ? 1.15 : 1.0,
                                      ),
                                      duration: const Duration(
                                        milliseconds: 350,
                                      ),
                                      curve: Curves.elasticOut,
                                      builder: (_, v, child) => Transform.scale(
                                        scale: v,
                                        child: child,
                                      ),
                                      child: Text(
                                        h['emoji'],
                                        style: const TextStyle(fontSize: 24),
                                      ),
                                    ),

                                    const SizedBox(width: 12),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          AnimatedDefaultTextStyle(
                                            duration: const Duration(
                                              milliseconds: 200,
                                            ),
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: done
                                                  ? col
                                                  : th.textPri(dark),
                                              decoration: done
                                                  ? TextDecoration.lineThrough
                                                  : TextDecoration.none,
                                              decorationColor: col,
                                            ),
                                            child: Text(h['name']),
                                          ),
                                          if (prog > 0)
                                            AnimatedOpacity(
                                              opacity: 1.0,
                                              duration: const Duration(
                                                milliseconds: 200,
                                              ),
                                              child: Text(
                                                widget.label,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: col,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),

                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Text(
                                              '🔥',
                                              style: TextStyle(fontSize: 12),
                                            ),
                                            const SizedBox(width: 2),
                                            Text(
                                              '${h['streak']}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: col,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 250,
                                          ),
                                          child: done
                                              ? Text(
                                                  'Done ✓',
                                                  key: const ValueKey('done'),
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    color: col,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                )
                                              : prog == 0
                                              ? Text(
                                                  '← swipe →',
                                                  key: const ValueKey('hint'),
                                                  style: TextStyle(
                                                    fontSize: 9,
                                                    color: th
                                                        .textSec(dark)
                                                        .withOpacity(0.4),
                                                  ),
                                                )
                                              : const SizedBox.shrink(
                                                  key: ValueKey('empty'),
                                                ),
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Action Button ─────────────────────────────────────────────────
class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({
    required this.icon,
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
      child: Container(
        width: 62,
        margin: const EdgeInsets.only(left: 4, bottom: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// HABIT DETAIL PAGE
// ════════════════════════════════════════════════════════════════
class HabitDetailPage extends StatefulWidget {
  final Map<String, dynamic> habit;
  final Function(double progress, bool done) onUpdate;
  const HabitDetailPage({
    super.key,
    required this.habit,
    required this.onUpdate,
  });
  @override
  State<HabitDetailPage> createState() => _HabitDetailPageState();
}

class _HabitDetailPageState extends State<HabitDetailPage>
    with TickerProviderStateMixin {
  late double _current;
  late double _goal;
  late bool _done;
  late String _unit;
  int _tab = 0;

  late AnimationController _ringCtrl;
  late Animation<double> _ringAnim;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;
  late AnimationController _entranceCtrl;
  late ConfettiController _confetti;

  final List<double> _dna = List.generate(
    30,
    (i) => math.Random(i * 7).nextDouble(),
  );

  final List<Map<String, dynamic>> _energy = [
    {'hour': '6 AM', 'score': 0.3},
    {'hour': '8 AM', 'score': 0.7},
    {'hour': '10 AM', 'score': 0.9},
    {'hour': '12 PM', 'score': 0.6},
    {'hour': '3 PM', 'score': 0.8},
    {'hour': '6 PM', 'score': 0.5},
    {'hour': '9 PM', 'score': 0.4},
  ];

  int get _momentum {
    final streak = widget.habit['streak'] as int? ?? 0;
    final prog = _goal > 0 ? _current / _goal : 0.0;
    return ((streak * 5 + prog * 50).clamp(0, 100)).round();
  }

  Color get _col => widget.habit['color'] as Color;

  @override
  void initState() {
    super.initState();
    _goal = (widget.habit['goal'] as num?)?.toDouble() ?? 1.0;
    _current = ((widget.habit['progress'] as num?)?.toDouble() ?? 0.0) * _goal;
    _done = widget.habit['done'] as bool? ?? false;
    _unit = widget.habit['unit'] as String? ?? 'done';

    _ringCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _ringAnim = CurvedAnimation(parent: _ringCtrl, curve: Curves.easeOutCubic);

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(
      begin: 0.97,
      end: 1.04,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _confetti = ConfettiController(duration: const Duration(seconds: 3));

    final initProg = _goal > 0 ? _current / _goal : 0.0;
    _ringCtrl.forward(from: initProg.clamp(0.0, 1.0));
    _entranceCtrl.forward();
    if (_done) _confetti.play();
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    _pulseCtrl.dispose();
    _entranceCtrl.dispose();
    _confetti.dispose();
    super.dispose();
  }

  void _adjust(double delta) {
    setState(() {
      _current = (_current + delta).clamp(0, _goal);
      _done = _current >= _goal;
    });
    final prog = _goal > 0 ? (_current / _goal).clamp(0.0, 1.0) : 0.0;
    _ringCtrl.animateTo(
      prog,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
    widget.onUpdate(prog, _done);
    if (_done) {
      SoundEngine().complete();
      _confetti.play();
    } else
      SoundEngine().tap();
  }

  void _reset() {
    setState(() {
      _current = 0;
      _done = false;
    });
    _ringCtrl.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
    widget.onUpdate(0, false);
    SoundEngine().tap();
  }

  double get _step {
    switch (_unit) {
      case 'L':
        return 0.25;
      case 'min':
        return 5.0;
      case 'kcal':
        return 50.0;
      case 'steps':
        return 500.0;
      case 'km':
        return 0.5;
      default:
        return 1.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final emoji = widget.habit['emoji'] as String? ?? '⭐';
    final name = widget.habit['name'] as String? ?? 'Habit';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background gradient
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: dark
                    ? [_col.withOpacity(0.28), th.bg(dark)]
                    : [_col.withOpacity(0.12), const Color(0xFFF0F7F4)],
              ),
            ),
          ),

          SafeArea(
            child: FadeTransition(
              opacity: _entranceCtrl,
              child: Column(
                children: [
                  // App bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      children: [
                        _glassBtn(
                          icon: Icons.arrow_back_ios_new_rounded,
                          onTap: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  emoji,
                                  style: const TextStyle(fontSize: 20),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  name,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: dark ? Colors.white : _col,
                                    decoration: TextDecoration.underline,
                                    decorationColor: _col,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        _glassBtn(
                          icon: Icons.more_horiz_rounded,
                          onTap: () => _showOptions(dark, th),
                        ),
                      ],
                    ),
                  ),

                  // Tabs
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: Row(
                      children: ['Progress', 'Stats'].asMap().entries.map((e) {
                        final active = _tab == e.key;
                        return GestureDetector(
                          onTap: () {
                            SoundEngine().tap();
                            setState(() => _tab = e.key);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? _col
                                  : Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: active
                                    ? _col
                                    : Colors.white.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              e.value,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: active
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _tab == 0
                          ? _progressTab(dark, th, emoji)
                          : _statsTab(dark, th),
                    ),
                  ),

                  if (_tab == 0) _bottomBar(dark),
                ],
              ),
            ),
          ),

          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              numberOfParticles: 40,
              colors: [
                _col,
                Colors.white,
                const Color(0xFFFFB347),
                const Color(0xFFFF6B9D),
                Colors.teal,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassBtn({required IconData icon, required VoidCallback onTap}) =>
      GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Icon(icon, size: 18, color: Colors.white),
            ),
          ),
        ),
      );

  Widget _progressTab(bool dark, HabifyTheme th, String emoji) {
    return SingleChildScrollView(
      key: const ValueKey('progress'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        children: [
          // Ring
          AnimatedBuilder(
            animation: Listenable.merge([_ringAnim, _pulseAnim]),
            builder: (_, __) {
              final scale = _done ? _pulseAnim.value : 1.0;
              return Transform.scale(
                scale: scale,
                child: SizedBox(
                  width: 220,
                  height: 220,
                  child: CustomPaint(
                    painter: _RingPainter(
                      progress: _ringAnim.value,
                      color: _col,
                      done: _done,
                      dark: dark,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.8, end: 1.0),
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.elasticOut,
                            builder: (_, v, child) =>
                                Transform.scale(scale: v, child: child),
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 38),
                            ),
                          ),
                          const SizedBox(height: 4),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Text(
                              _unit == 'done'
                                  ? (_done ? '✓' : '0/1')
                                  : (_current % 1 == 0
                                        ? '${_current.toInt()}'
                                        : _current.toStringAsFixed(1)),
                              key: ValueKey(_current),
                              style: TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.w900,
                                color: _done
                                    ? _col
                                    : dark
                                    ? Colors.white
                                    : _col.withOpacity(0.85),
                              ),
                            ),
                          ),
                          Text(
                            _unit == 'done'
                                ? (_done ? 'Complete!' : 'tap + to log')
                                : '/ $_goal$_unit',
                            style: TextStyle(
                              fontSize: 13,
                              color: dark
                                  ? Colors.white.withOpacity(0.5)
                                  : _col.withOpacity(0.55),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          // Momentum
          _card(
            dark,
            '⚡ Momentum Score',
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              '$_momentum',
                              key: ValueKey(_momentum),
                              style: TextStyle(
                                fontSize: 46,
                                fontWeight: FontWeight.w900,
                                color: _col,
                                height: 1,
                              ),
                            ),
                          ),
                          Text(
                            '/100',
                            style: TextStyle(
                              fontSize: 15,
                              color: dark
                                  ? Colors.white38
                                  : _col.withOpacity(0.4),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _momentum >= 80
                            ? 'You\'re on fire! 🔥'
                            : _momentum >= 50
                            ? 'Good momentum!'
                            : _momentum >= 25
                            ? 'Building consistency…'
                            : 'Start your streak today!',
                        style: TextStyle(
                          fontSize: 13,
                          color: dark ? Colors.white60 : Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: _momentum / 100),
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, __) => ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: v,
                            backgroundColor: _col.withOpacity(0.12),
                            valueColor: AlwaysStoppedAnimation(_col),
                            minHeight: 8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                SizedBox(
                  width: 64,
                  height: 64,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: _momentum / 100),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, __) => CustomPaint(
                      painter: _MiniArc(progress: v, color: _col),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Habit DNA
          _card(
            dark,
            '🧬 Habit DNA — Last 30 Days',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your unique completion fingerprint',
                  style: TextStyle(
                    fontSize: 12,
                    color: dark ? Colors.white38 : Colors.black38,
                  ),
                ),
                const SizedBox(height: 10),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (_, anim, __) => SizedBox(
                    height: 52,
                    child: Row(
                      children: List.generate(30, (i) {
                        final val = _dna[i];
                        return Expanded(
                          child: AnimatedContainer(
                            duration: Duration(milliseconds: 300 + i * 20),
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            height: (12 + val * 40) * anim,
                            decoration: BoxDecoration(
                              color: val > 0.7
                                  ? _col
                                  : val > 0.4
                                  ? _col.withOpacity(0.5)
                                  : _col.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '30 days ago',
                      style: TextStyle(
                        fontSize: 10,
                        color: dark ? Colors.white38 : Colors.black38,
                      ),
                    ),
                    Text(
                      'Today',
                      style: TextStyle(
                        fontSize: 10,
                        color: dark ? Colors.white38 : Colors.black38,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // AI Insight
          _card(
            dark,
            '🤖 AI Insight',
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _col.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: _col.withOpacity(0.3)),
                  ),
                  child: Center(
                    child: Text(
                      widget.habit['emoji'] as String? ?? '⭐',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _aiInsight,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: dark
                              ? Colors.white.withOpacity(0.85)
                              : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Based on your ${widget.habit['streak'] ?? 0}-day streak',
                        style: TextStyle(
                          fontSize: 11,
                          color: dark ? Colors.white38 : _col.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Energy Timeline
          _card(
            dark,
            '⏰ Best Time For You',
            child: Column(
              children: [
                Text(
                  'When you perform best',
                  style: TextStyle(
                    fontSize: 12,
                    color: dark ? Colors.white38 : Colors.black38,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _energy.map((slot) {
                    final score = slot['score'] as double;
                    final isBest =
                        score ==
                        _energy
                            .map((s) => s['score'] as double)
                            .reduce(math.max);
                    return Column(
                      children: [
                        if (isBest)
                          Text(
                            'Best',
                            style: TextStyle(
                              fontSize: 9,
                              color: _col,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        const SizedBox(height: 2),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: score),
                          duration: Duration(
                            milliseconds: 600 + _energy.indexOf(slot) * 80,
                          ),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, __) => Container(
                            width: 28,
                            height: 14 + v * 50,
                            decoration: BoxDecoration(
                              color: isBest
                                  ? _col
                                  : _col.withOpacity(0.2 + v * 0.4),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          slot['hour'],
                          style: TextStyle(
                            fontSize: 9,
                            color: isBest
                                ? _col
                                : dark
                                ? Colors.white38
                                : Colors.black38,
                            fontWeight: isBest
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _statsTab(bool dark, HabifyTheme th) {
    final streak = widget.habit['streak'] as int? ?? 0;
    return SingleChildScrollView(
      key: const ValueKey('stats'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              _statCard(dark, '🔥', 'Current Streak', '$streak days', _col),
              _statCard(
                dark,
                '🏆',
                'Best Streak',
                '${streak + 2} days',
                const Color(0xFFFFB347),
              ),
              _statCard(
                dark,
                '✅',
                'Total Done',
                '${streak * 3}',
                const Color(0xFF4ECDC4),
              ),
              _statCard(
                dark,
                '📅',
                'Perfect Days',
                '${(streak * 0.8).round()}',
                const Color(0xFFB19CD9),
              ),
            ],
          ),
          const SizedBox(height: 14),

          _card(
            dark,
            '📊 This Week',
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su']
                  .asMap()
                  .entries
                  .map((e) {
                    final vals = [0.8, 1.0, 0.6, 1.0, 0.4, 0.9, 0.2];
                    final isToday = e.key == DateTime.now().weekday - 1;
                    return Column(
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: vals[e.key]),
                          duration: Duration(milliseconds: 500 + e.key * 60),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, __) => Container(
                            width: 32,
                            height: 60 * v,
                            decoration: BoxDecoration(
                              color: v >= 1.0
                                  ? _col
                                  : _col.withOpacity(0.25 + v * 0.4),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          e.value,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isToday
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: isToday
                                ? _col
                                : dark
                                ? Colors.white38
                                : Colors.black38,
                          ),
                        ),
                      ],
                    );
                  })
                  .toList(),
            ),
          ),

          const SizedBox(height: 12),

          _card(
            dark,
            '📈 Monthly Rate',
            child: Row(
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 0.72),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, __) => CustomPaint(
                      painter: _MiniArc(progress: v, color: _col),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '72%',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: _col,
                      ),
                    ),
                    Text(
                      'this month',
                      style: TextStyle(
                        fontSize: 13,
                        color: dark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '↑ 8% from last month',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF52C9A0),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _bottomBar(bool dark) => ClipRRect(
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(dark ? 0.05 : 0.25),
          border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.18)),
          ),
        ),
        child: Row(
          children: [
            _circBtn(
              Icons.refresh_rounded,
              dark ? Colors.white60 : _col.withOpacity(0.6),
              _reset,
            ),
            const SizedBox(width: 10),
            _circBtn(
              Icons.remove_rounded,
              dark ? Colors.white70 : _col,
              () => _adjust(-_step),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: _done ? null : () => _adjust(_step),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 52,
                  decoration: BoxDecoration(
                    color: _done ? _col.withOpacity(0.35) : _col,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: _done
                        ? []
                        : [
                            BoxShadow(
                              color: _col.withOpacity(0.38),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                  ),
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Text(
                        _done
                            ? '✓ Complete!'
                            : 'Add ${_step % 1 == 0 ? _step.toInt() : _step} $_unit',
                        key: ValueKey(_done),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _circBtn(
              Icons.add_rounded,
              dark ? Colors.white70 : _col,
              () => _adjust(_step),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _circBtn(IconData icon, Color color, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.18),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.25)),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
      );

  Widget _card(bool dark, String title, {required Widget child}) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(dark ? 0.06 : 0.42),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: dark
                    ? Colors.white.withOpacity(0.8)
                    : _col.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    ),
  );

  Widget _statCard(
    bool dark,
    String icon,
    String label,
    String value,
    Color col,
  ) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(dark ? 0.06 : 0.42),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: col.withOpacity(0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: col,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: dark ? Colors.white54 : Colors.black45,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  String get _aiInsight {
    final streak = widget.habit['streak'] as int? ?? 0;
    final prog = _goal > 0 ? _current / _goal : 0.0;
    if (_done)
      return 'Amazing! You completed "${widget.habit['name']}" today. Consistency builds neural pathways — you\'re rewiring your brain!';
    if (streak >= 7)
      return 'You\'ve maintained a ${streak}-day streak! Habits become automatic after 21 days. You\'re ${(21 - streak).abs()} days away!';
    if (prog > 0.5)
      return 'You\'re halfway there! Your brain is already releasing dopamine — use that momentum to finish strong.';
    if (streak == 0)
      return 'Every expert was once a beginner. Starting today puts you ahead of everyone who waits for tomorrow.';
    return 'A ${streak}-day streak means you\'ve rewired your brain ${streak} times. Each completion makes the next one easier.';
  }

  void _showOptions(bool dark, HabifyTheme th) => showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: th.surface(dark).withOpacity(0.9),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              ...[
                [
                  Icons.refresh_rounded,
                  'Reset Progress',
                  _col,
                  () {
                    _reset();
                    Navigator.pop(context);
                  },
                ],
                [
                  Icons.edit_outlined,
                  'Edit Habit',
                  _col,
                  () => Navigator.pop(context),
                ],
                [
                  Icons.notifications_outlined,
                  'Set Reminder',
                  _col,
                  () => Navigator.pop(context),
                ],
                [
                  Icons.delete_outline_rounded,
                  'Delete Habit',
                  const Color(0xFFFF6B6B),
                  () => Navigator.pop(context),
                ],
              ].map(
                (item) => GestureDetector(
                  onTap: () {
                    SoundEngine().tap();
                    (item[3] as Function)();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: (item[2] as Color).withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item[0] as IconData,
                            color: item[2] as Color,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Text(
                          item[1] as String,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: th.textPri(dark),
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: th.textSec(dark),
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// ── Ring Painter ──────────────────────────────────────────────────
class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final bool done, dark;
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.done,
    required this.dark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.44;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = color.withOpacity(0.10)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18,
    );
    if (progress <= 0) return;
    if (done) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = color.withOpacity(0.12)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 28
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
    }
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0, 1),
      false,
      Paint()
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: 3 * math.pi / 2,
          colors: [color.withOpacity(0.5), color, color],
        ).createShader(Rect.fromCircle(center: c, radius: r))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..strokeCap = StrokeCap.round,
    );
    if (progress < 1.0) {
      final angle = -math.pi / 2 + 2 * math.pi * progress;
      final tx = c.dx + r * math.cos(angle);
      final ty = c.dy + r * math.sin(angle);
      canvas.drawCircle(Offset(tx, ty), 9, Paint()..color = Colors.white);
      canvas.drawCircle(
        Offset(tx, ty),
        12,
        Paint()
          ..color = color.withOpacity(0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.progress != progress || o.done != done;
}

// ── Mini Arc Painter ──────────────────────────────────────────────
class _MiniArc extends CustomPainter {
  final double progress;
  final Color color;
  const _MiniArc({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.42;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = color.withOpacity(0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7,
    );
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round,
      );
    }
    final pct = '${(progress * 100).round()}%';
    final tp = TextPainter(
      text: TextSpan(
        text: pct,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_MiniArc o) => o.progress != progress;
}
