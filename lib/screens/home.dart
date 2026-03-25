import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'dart:ui';
import 'dart:math' as math;
import '../theme.dart';
import '../widgets/glass_widgets.dart';
import 'add_habit.dart';
import 'mood_tracker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ConfettiController _confettiCtrl;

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

  void _onDrag(int index, double dx, double w, double velocity) {
    final i = _habits.indexOf(_filtered[index]);
    final prog = (dx / w).clamp(0.0, 1.0);
    final locked = _habits[i]['locked'] as double? ?? 0.0;
    // Allow drag in both directions but never below locked checkpoint
    final newProg = prog < locked ? locked : prog;
    final wasDone = _habits[i]['done'] as bool;
    setState(() {
      _habits[i]['progress'] = newProg;
    });
    if (!wasDone && (velocity > 800 || newProg >= 0.98)) {
      setState(() {
        _habits[i]['done'] = true;
        _habits[i]['progress'] = 1.0;
        _habits[i]['locked'] = 1.0;
      });
      SoundEngine().complete();
      _confettiCtrl.play();
    }
  }

  void _saveDragCheckpoint(int index) {
    final i = _habits.indexOf(_filtered[index]);
    final prog = _habits[i]['progress'] as double;
    setState(() {
      _habits[i]['locked'] = prog;
    });
  }

  void _skipHabit(int originalIndex) {
    setState(() {
      _habits[originalIndex]['done'] = true;
      _habits[originalIndex]['progress'] = 1.0;
      _habits[originalIndex]['skipped'] = true;
    });
    SoundEngine().tap();
  }

  void _hideHabit(int originalIndex) {
    setState(() {
      _habits[originalIndex]['hidden'] = true;
    });
    SoundEngine().tap();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_habits[originalIndex]['name']} hidden for today'),
        backgroundColor: HabifyTheme().accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () =>
              setState(() => _habits[originalIndex]['hidden'] = false),
        ),
      ),
    );
  }

  void _updateHabit(int originalIndex, double progress, bool done) {
    setState(() {
      _habits[originalIndex]['progress'] = progress;
      _habits[originalIndex]['done'] = done;
    });
    if (done) _confettiCtrl.play();
  }

  String _progressLabel(Map h) {
    final p = h['progress'] as double;
    final goal = h['goal'] as double;
    final unit = h['unit'] as String;
    if (unit == 'done') return (h['done'] as bool) ? 'Done ✓' : '0/1';
    return '${(p * goal).toStringAsFixed(unit == 'L' ? 1 : 0)}/$goal$unit';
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
                      GlassBox(
                        child: const Text('😊', style: TextStyle(fontSize: 20)),
                      ),
                    ],
                  ),
                ),

                // ── Week strip ───────────────────────────────────────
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

                // ── Filters ──────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                              child: HabifyFilterChip(
                                label: s,
                                active: _statusFilter == s,
                                accent: accent,
                                onTap: () => setState(() => _statusFilter = s),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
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
                                            child: HabifyFilterChip(
                                              label: s,
                                              active: _timeFilter == s,
                                              accent: accent,
                                              onTap: () => setState(
                                                () => _timeFilter = s,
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
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // ── Habit list ───────────────────────────────────────
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('🎉', style: TextStyle(fontSize: 48)),
                              const SizedBox(height: 12),
                              Text(
                                _statusFilter == 'Unmet' && done == total
                                    ? 'All habits complete! 🎉'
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
                          itemBuilder: (ctx, i) {
                            final habit = filtered[i];
                            final originalIndex = _habits.indexOf(habit);
                            return _HabitCard(
                              habit: habit,
                              label: _progressLabel(habit),
                              onDrag: (dx, w, vel) => _onDrag(i, dx, w, vel),
                              onRelease: (prog) => _saveDragCheckpoint(i),
                              onSkip: () => _skipHabit(originalIndex),
                              onHide: () => _hideHabit(originalIndex),
                              onTap: () {
                                SoundEngine().tap();
                                Navigator.push(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (_, __, ___) =>
                                        HabitDetailPage(
                                          habit: habit,
                                          onUpdate: (progress, done) =>
                                              _updateHabit(
                                                originalIndex,
                                                progress,
                                                done,
                                              ),
                                        ),
                                    transitionsBuilder: (_, anim, __, child) =>
                                        SlideTransition(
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
                                    transitionDuration: const Duration(
                                      milliseconds: 350,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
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
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 💡 AI / Mood button
          FloatingActionButton.small(
            heroTag: 'ai',
            onPressed: () {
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
            backgroundColor: const Color(0xFFFFB347).withOpacity(0.9),
            child: const Text('💡', style: TextStyle(fontSize: 18)),
          ),
          const SizedBox(height: 8),
          // + Add habit button
          FloatingActionButton(
            heroTag: 'add',
            onPressed: () {
              SoundEngine().tap();
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, __, ___) => AddHabitPage(
                    onSave: (habit) {
                      setState(() => _habits.add(habit));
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
                  transitionDuration: const Duration(milliseconds: 350),
                ),
              );
            },
            backgroundColor: accent.withOpacity(0.9),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// HABIT CARD — drag only, tap opens detail
// ════════════════════════════════════════════════════════════════
// ════════════════════════════════════════════════════════════════
// HABIT CARD — one-way drag, stick on release, swipe left = actions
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

  static const double _actionWidth = 260.0;

  @override
  void initState() {
    super.initState();
    _lockedProgress = widget.habit['locked'] as double? ?? 0.0;
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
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
    // Sync locked from habit data (updated after drag release or detail page)
    _lockedProgress = widget.habit['locked'] as double? ?? 0.0;
    if (widget.habit['done'] == true && old.habit['done'] == false) {
      _glowCtrl.forward(from: 0);
    }
    if (widget.habit['done'] == false && old.habit['done'] == true) {
      _glowCtrl.reset();
    }
  }

  void _closeActions() => setState(() {
    _swipeOffset = 0;
    _actionsVisible = false;
  });

  @override
  Widget build(BuildContext context) {
    final h = widget.habit;
    final prog = (h['progress'] as double).clamp(0.0, 1.0);
    final done = h['done'] as bool;
    final col = h['color'] as Color;
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final w = MediaQuery.of(context).size.width - 40;

    return SizedBox(
      height: 74,
      child: Stack(
        children: [
          // ── Action buttons behind card ────────────────────────
          Positioned.fill(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _ActionBtn(
                  icon: Icons.add_circle_outline_rounded,
                  label: 'Log',
                  color: const Color(0xFF52C9A0),
                  onTap: () {
                    _closeActions();
                    widget.onTap();
                  },
                ),
                _ActionBtn(
                  icon: Icons.skip_next_rounded,
                  label: 'Skip',
                  color: const Color(0xFFFFB347),
                  onTap: () {
                    _closeActions();
                    widget.onSkip();
                  },
                ),
                _ActionBtn(
                  icon: Icons.visibility_off_outlined,
                  label: 'Hide',
                  color: const Color(0xFF45B7D1),
                  onTap: () {
                    _closeActions();
                    widget.onHide();
                  },
                ),
                _ActionBtn(
                  icon: Icons.refresh_rounded,
                  label: 'Reset',
                  color: const Color(0xFFB19CD9),
                  onTap: () {
                    _closeActions();
                    setState(() => _lockedProgress = 0);
                    widget.onDrag(0, 1, 0);
                    widget.onRelease(0);
                  },
                ),
              ],
            ),
          ),

          // ── Main card ─────────────────────────────────────────
          AnimatedBuilder(
            animation: _glowAnim,
            builder: (_, __) => Transform.translate(
              offset: Offset(_swipeOffset, 0),
              child: GestureDetector(
                onTap: () {
                  if (_actionsVisible) {
                    _closeActions();
                    return;
                  }
                  if (!_isDragging && _dragTotalDx < 8) widget.onTap();
                },
                onHorizontalDragStart: (d) {
                  _isDragging = true;
                  _dragTotalDx = 0;
                  SoundEngine().swipe();
                },
                onHorizontalDragUpdate: (d) {
                  _dragTotalDx += d.delta.dx.abs();

                  if (d.delta.dx > 0 && _actionsVisible) {
                    // Close actions when dragging right
                    setState(() {
                      _swipeOffset = 0;
                      _actionsVisible = false;
                    });
                    return;
                  }

                  if (d.delta.dx < 0 && prog <= _lockedProgress + 0.01) {
                    // Swipe left to reveal actions (only when at/near checkpoint)
                    if (!done) {
                      final newOffset = (_swipeOffset + d.delta.dx).clamp(
                        -_actionWidth,
                        0.0,
                      );
                      setState(() {
                        _swipeOffset = newOffset;
                        _actionsVisible = newOffset < -20;
                      });
                    }
                    return;
                  }

                  // Drag to adjust progress (both directions, clamped to locked)
                  final cardW = w;
                  final curDx = prog * cardW;
                  final newDx = (curDx + d.delta.dx).clamp(
                    _lockedProgress * cardW,
                    cardW,
                  );
                  widget.onDrag(newDx, cardW, 0);
                },
                onHorizontalDragEnd: (d) {
                  final vel = d.velocity.pixelsPerSecond.dx;
                  final cardW = w;

                  if (_swipeOffset < -20) {
                    // Snap actions open or closed
                    if (_swipeOffset < -_actionWidth / 2) {
                      setState(() {
                        _swipeOffset = -_actionWidth;
                        _actionsVisible = true;
                      });
                    } else {
                      setState(() {
                        _swipeOffset = 0;
                        _actionsVisible = false;
                      });
                    }
                  } else {
                    // Save checkpoint on release
                    widget.onRelease(prog);
                    setState(() => _lockedProgress = prog);

                    // Fast swipe = instant complete
                    if (vel > 800) {
                      widget.onDrag(cardW, cardW, vel);
                      widget.onRelease(1.0);
                      setState(() => _lockedProgress = 1.0);
                    }
                  }

                  Future.delayed(const Duration(milliseconds: 100), () {
                    if (mounted)
                      setState(() {
                        _isDragging = false;
                        _dragTotalDx = 0;
                      });
                  });
                },

                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        height: 62,
                        decoration: BoxDecoration(
                          color: done ? col.withOpacity(0.18) : th.cardBg(dark),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: done
                                ? col.withOpacity(0.5)
                                : th.glassBorder(dark),
                            width: done ? 1.5 : 1,
                          ),
                          boxShadow: done
                              ? [
                                  BoxShadow(
                                    color: col.withOpacity(
                                      0.25 * _glowAnim.value,
                                    ),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                        ),
                        child: Stack(
                          children: [
                            // ── Gradient progress fill ──────────────
                            if (prog > 0)
                              Positioned.fill(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: FractionallySizedBox(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: prog,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        // Lighter left → darker right
                                        gradient: LinearGradient(
                                          stops: const [0.0, 0.5, 1.0],
                                          colors: [
                                            col.withOpacity(done ? 0.15 : 0.12),
                                            col.withOpacity(done ? 0.35 : 0.28),
                                            col.withOpacity(done ? 0.65 : 0.55),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                            // ── Checkpoint lock line ────────────────
                            if (_lockedProgress > 0.02 &&
                                _lockedProgress < 0.98 &&
                                !done)
                              Positioned(
                                left: (_lockedProgress * w).clamp(0, w - 2),
                                top: 8,
                                bottom: 8,
                                child: Container(
                                  width: 2.5,
                                  decoration: BoxDecoration(
                                    color: col.withOpacity(0.6),
                                    borderRadius: BorderRadius.circular(2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: col.withOpacity(0.4),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                            // ── Card content ────────────────────────
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    h['emoji'],
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          h['name'],
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: done
                                                ? col
                                                : th.textPri(dark),
                                            decoration: done
                                                ? TextDecoration.lineThrough
                                                : null,
                                            decorationColor: col,
                                          ),
                                        ),
                                        if (prog > 0)
                                          Text(
                                            widget.label,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: col,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Row(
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
                                      if (done)
                                        Text(
                                          'Done ✓',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: col,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        )
                                      else if (prog == 0)
                                        Text(
                                          '← swipe →',
                                          style: TextStyle(
                                            fontSize: 9,
                                            color: th
                                                .textSec(dark)
                                                .withOpacity(0.4),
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
            const SizedBox(height: 4),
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
  int _tab = 0; // 0 = main, 1 = stat
  String _memo = '';

  // Animations
  late AnimationController _ringCtrl;
  late Animation<double> _ringAnim;
  late AnimationController _completeCtrl;
  late Animation<double> _completePulse;
  late ConfettiController _confetti;

  // Momentum score (0-100)
  int get _momentumScore {
    final streak = widget.habit['streak'] as int;
    final progress = _current / _goal;
    return ((streak * 5 + progress * 50).clamp(0, 100)).round();
  }

  // 30-day DNA grid (mock data)
  final List<double> _dnaGrid = List.generate(
    30,
    (i) => math.Random(i * 7).nextDouble(),
  );

  // Energy timeline (mock best hours)
  final List<Map<String, dynamic>> _energySlots = [
    {'hour': '6 AM', 'score': 0.3},
    {'hour': '8 AM', 'score': 0.7},
    {'hour': '10 AM', 'score': 0.9},
    {'hour': '12 PM', 'score': 0.6},
    {'hour': '3 PM', 'score': 0.8},
    {'hour': '6 PM', 'score': 0.5},
    {'hour': '9 PM', 'score': 0.4},
  ];

  @override
  void initState() {
    super.initState();
    _goal = widget.habit['goal'] as double;
    _current = (widget.habit['progress'] as double) * _goal;
    _done = widget.habit['done'] as bool;
    _unit = widget.habit['unit'] as String;

    _ringCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _ringAnim = CurvedAnimation(parent: _ringCtrl, curve: Curves.easeOutCubic);
    _ringCtrl.forward(from: widget.habit['progress'] as double);

    _completeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _completePulse = Tween<double>(
      begin: 0.97,
      end: 1.03,
    ).animate(CurvedAnimation(parent: _completeCtrl, curve: Curves.easeInOut));

    _confetti = ConfettiController(duration: const Duration(seconds: 3));

    if (_done) _confetti.play();
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    _completeCtrl.dispose();
    _confetti.dispose();
    super.dispose();
  }

  void _adjust(double delta) {
    setState(() {
      _current = (_current + delta).clamp(0, _goal);
      final prog = _current / _goal;
      _done = prog >= 1.0;
      _ringCtrl.animateTo(
        prog,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    });
    widget.onUpdate(_current / _goal, _done);
    if (_done) {
      SoundEngine().complete();
      _confetti.play();
    } else {
      SoundEngine().tap();
    }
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

  void _markDone() {
    setState(() {
      _current = _goal;
      _done = true;
    });
    _ringCtrl.animateTo(
      1.0,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
    );
    widget.onUpdate(1.0, true);
    SoundEngine().complete();
    _confetti.play();
  }

  Color get _col => widget.habit['color'] as Color;

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final emoji = widget.habit['emoji'] as String;
    final name = widget.habit['name'] as String;
    final step = _unit == 'L' ? 0.25 : (_unit == 'min' ? 5.0 : 1.0);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background gradient matching habit color
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: dark
                    ? [_col.withOpacity(0.3), th.bg(dark)]
                    : [_col.withOpacity(0.15), const Color(0xFFF0F7F4)],
              ),
            ),
          ),

          // Glass background layer
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 0, sigmaY: 0),
            child: Container(color: Colors.transparent),
          ),

          SafeArea(
            child: Column(
              children: [
                // App bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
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
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.4),
                                ),
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(emoji, style: const TextStyle(fontSize: 20)),
                              const SizedBox(width: 8),
                              Text(
                                name,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: dark
                                      ? Colors.white
                                      : _col.withOpacity(0.9),
                                  decoration: TextDecoration.underline,
                                  decorationColor: _col,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.transparent,
                          builder: (_) => _OptionsSheet(
                            col: _col,
                            dark: dark,
                            th: th,
                            onReset: _reset,
                          ),
                        ),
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
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.4),
                                ),
                              ),
                              child: const Icon(
                                Icons.more_horiz_rounded,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Tab bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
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
                          margin: const EdgeInsets.only(right: 12),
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
                  child: _tab == 0
                      ? _buildProgressTab(dark, th, emoji, step)
                      : _buildStatsTab(dark, th),
                ),

                // Bottom actions
                if (_tab == 0) _buildBottomActions(dark, th, step),
              ],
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

  Widget _buildProgressTab(
    bool dark,
    HabifyTheme th,
    String emoji,
    double step,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 16),

          // ── Big ring ────────────────────────────────────────
          AnimatedBuilder(
            animation: _ringAnim,
            builder: (_, __) {
              final prog = _ringAnim.value;
              return AnimatedBuilder(
                animation: _completePulse,
                builder: (_, __) {
                  final scale = _done ? _completePulse.value : 1.0;
                  return Transform.scale(
                    scale: scale,
                    child: SizedBox(
                      width: 220,
                      height: 220,
                      child: CustomPaint(
                        painter: _DetailRingPainter(
                          progress: prog,
                          color: _col,
                          done: _done,
                          dark: dark,
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(emoji, style: const TextStyle(fontSize: 36)),
                              const SizedBox(height: 4),
                              Text(
                                _unit == 'done'
                                    ? (_done ? '✓' : '0/1')
                                    : '${_current % 1 == 0 ? _current.toInt() : _current.toStringAsFixed(1)}',
                                style: TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.w900,
                                  color: _done
                                      ? _col
                                      : (dark
                                            ? Colors.white
                                            : _col.withOpacity(0.8)),
                                ),
                              ),
                              Text(
                                _unit == 'done'
                                    ? (_done ? 'Complete!' : 'Not done')
                                    : '/$_goal$_unit',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: dark
                                      ? Colors.white.withOpacity(0.6)
                                      : _col.withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),

          const SizedBox(height: 24),

          // ── Momentum Score ──────────────────────────────────
          _glassSection(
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
                          Text(
                            '$_momentumScore',
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w900,
                              color: _col,
                              height: 1,
                            ),
                          ),
                          Text(
                            '/100',
                            style: TextStyle(
                              fontSize: 16,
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
                        _momentumScore >= 80
                            ? 'You\'re on fire! 🔥'
                            : _momentumScore >= 50
                            ? 'Good momentum, keep going!'
                            : _momentumScore >= 25
                            ? 'Building consistency…'
                            : 'Start your streak today!',
                        style: TextStyle(
                          fontSize: 13,
                          color: dark ? Colors.white60 : Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: _momentumScore / 100,
                          backgroundColor: _col.withOpacity(0.15),
                          valueColor: AlwaysStoppedAnimation(_col),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Circular momentum indicator
                SizedBox(
                  width: 64,
                  height: 64,
                  child: CustomPaint(
                    painter: _MiniArcPainter(
                      progress: _momentumScore / 100,
                      color: _col,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ── Habit DNA ───────────────────────────────────────
          _glassSection(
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
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  child: Row(
                    children: List.generate(30, (i) {
                      final val = _dnaGrid[i];
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color: val > 0.7
                                ? _col
                                : val > 0.4
                                ? _col.withOpacity(0.5)
                                : _col.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          height: 20 + val * 28,
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 8),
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

          // ── AI Insight ──────────────────────────────────────
          _glassSection(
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
                      widget.habit['emoji'],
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
                        _getAiInsight(),
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: dark
                              ? Colors.white.withOpacity(0.85)
                              : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Based on your ${widget.habit['streak']}-day streak',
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

          // ── Energy Timeline ─────────────────────────────────
          _glassSection(
            dark,
            '⏰ Best Time For You',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'When you perform this habit best',
                  style: TextStyle(
                    fontSize: 12,
                    color: dark ? Colors.white38 : Colors.black38,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _energySlots.map((slot) {
                    final score = slot['score'] as double;
                    final isBest =
                        score ==
                        _energySlots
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
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        const SizedBox(height: 2),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 600),
                          width: 28,
                          height: 16 + score * 48,
                          decoration: BoxDecoration(
                            color: isBest
                                ? _col
                                : _col.withOpacity(0.25 + score * 0.3),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          slot['hour'],
                          style: TextStyle(
                            fontSize: 9,
                            color: isBest
                                ? _col
                                : (dark ? Colors.white38 : Colors.black38),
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

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildStatsTab(bool dark, HabifyTheme th) {
    final streak = widget.habit['streak'] as int;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Stats grid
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
                '$streak days',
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
          const SizedBox(height: 16),

          // Weekly completion
          _glassSection(
            dark,
            '📊 This Week',
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su']
                      .asMap()
                      .entries
                      .map((e) {
                        final vals = [0.8, 1.0, 0.6, 1.0, 0.4, 0.9, 0.2];
                        final isToday = e.key == DateTime.now().weekday - 1;
                        return Column(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 600),
                              width: 32,
                              height: 60 * vals[e.key],
                              decoration: BoxDecoration(
                                color: vals[e.key] >= 1.0
                                    ? _col
                                    : _col.withOpacity(0.3 + vals[e.key] * 0.4),
                                borderRadius: BorderRadius.circular(8),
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
                                    : (dark ? Colors.white38 : Colors.black38),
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

          const SizedBox(height: 12),

          // Monthly rate
          _glassSection(
            dark,
            '📈 Monthly Rate',
            child: Row(
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: CustomPaint(
                    painter: _MiniArcPainter(progress: 0.72, color: _col),
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '72%',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: _col,
                      ),
                    ),
                    Text(
                      'completion this month',
                      style: TextStyle(
                        fontSize: 13,
                        color: dark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '↑ 8% from last month',
                      style: TextStyle(
                        fontSize: 12,
                        color: const Color(0xFF52C9A0),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildBottomActions(bool dark, HabifyTheme th, double step) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(dark ? 0.05 : 0.3),
            border: Border(
              top: BorderSide(color: Colors.white.withOpacity(0.2)),
            ),
          ),
          child: Row(
            children: [
              // Reset
              GestureDetector(
                onTap: _reset,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.3)),
                  ),
                  child: Icon(
                    Icons.refresh_rounded,
                    color: dark ? Colors.white70 : _col.withOpacity(0.7),
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Minus
              GestureDetector(
                onTap: () => _adjust(-step),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.3)),
                  ),
                  child: Icon(
                    Icons.remove_rounded,
                    color: dark ? Colors.white70 : _col,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Add button (center)
              Expanded(
                child: GestureDetector(
                  onTap: _done ? null : () => _adjust(step),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 52,
                    decoration: BoxDecoration(
                      color: _done ? _col.withOpacity(0.4) : _col,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: _done
                          ? []
                          : [
                              BoxShadow(
                                color: _col.withOpacity(0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                    ),
                    child: Center(
                      child: Text(
                        _done
                            ? '✓ Complete!'
                            : 'Add ${step % 1 == 0 ? step.toInt() : step} $_unit',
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
              const SizedBox(width: 8),

              // Plus
              GestureDetector(
                onTap: () => _adjust(step),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.3)),
                  ),
                  child: Icon(
                    Icons.add_rounded,
                    color: dark ? Colors.white70 : _col,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glassSection(bool dark, String title, {required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(dark ? 0.07 : 0.45),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.3)),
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
  }

  Widget _statCard(
    bool dark,
    String icon,
    String label,
    String value,
    Color col,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(dark ? 0.07 : 0.45),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: col.withOpacity(0.3)),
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
  }

  String _getAiInsight() {
    final streak = widget.habit['streak'] as int;
    final prog = _current / _goal;
    if (_done)
      return 'Amazing! You completed "${widget.habit['name']}" today. Your consistency is building real neural pathways — keep this up!';
    if (streak >= 7)
      return 'You\'ve maintained a ${streak}-day streak! Research shows habits become automatic after 21 days. You\'re ${21 - streak} days away from automation.';
    if (prog > 0.5)
      return 'You\'re more than halfway there! Your brain is already releasing dopamine in anticipation — use that momentum to finish strong.';
    if (streak == 0)
      return 'Every expert was once a beginner. Starting today puts you ahead of everyone who waits for tomorrow.';
    return 'A ${streak}-day streak means you\'ve already rewired your brain ${streak} times. Each completion makes the next one easier.';
  }
}

// ── Options Sheet ─────────────────────────────────────────────────
class _OptionsSheet extends StatelessWidget {
  final Color col;
  final bool dark;
  final HabifyTheme th;
  final VoidCallback onReset;
  const _OptionsSheet({
    required this.col,
    required this.dark,
    required this.th,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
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
              _optionTile(
                context,
                Icons.refresh_rounded,
                'Reset Progress',
                col,
                () {
                  onReset();
                  Navigator.pop(context);
                },
              ),
              _optionTile(
                context,
                Icons.edit_outlined,
                'Edit Habit',
                col,
                () => Navigator.pop(context),
              ),
              _optionTile(
                context,
                Icons.notifications_outlined,
                'Set Reminder',
                col,
                () => Navigator.pop(context),
              ),
              _optionTile(
                context,
                Icons.delete_outline_rounded,
                'Delete Habit',
                const Color(0xFFFF6B6B),
                () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _optionTile(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: () {
        SoundEngine().tap();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 14),
            Text(
              label,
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
    );
  }
}

// ── Painters ──────────────────────────────────────────────────────
class _DetailRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final bool done, dark;
  const _DetailRingPainter({
    required this.progress,
    required this.color,
    required this.done,
    required this.dark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.44;

    // Track
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = color.withOpacity(0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18,
    );

    // Progress arc
    if (progress > 0) {
      // Glow
      if (done) {
        canvas.drawCircle(
          c,
          r,
          Paint()
            ..color = color.withOpacity(0.15)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 28
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
        );
      }
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..shader = SweepGradient(
            startAngle: -math.pi / 2,
            endAngle: 3 * math.pi / 2,
            colors: [color.withOpacity(0.6), color, color],
          ).createShader(Rect.fromCircle(center: c, radius: r))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18
          ..strokeCap = StrokeCap.round,
      );

      // Leading dot
      if (progress < 1.0) {
        final angle = -math.pi / 2 + 2 * math.pi * progress;
        final tx = c.dx + r * math.cos(angle);
        final ty = c.dy + r * math.sin(angle);
        canvas.drawCircle(
          Offset(tx, ty),
          10,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.fill,
        );
        canvas.drawCircle(
          Offset(tx, ty),
          12,
          Paint()
            ..color = color.withOpacity(0.3)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DetailRingPainter o) =>
      o.progress != progress || o.done != done;
}

class _MiniArcPainter extends CustomPainter {
  final double progress;
  final Color color;
  const _MiniArcPainter({required this.progress, required this.color});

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
  bool shouldRepaint(_MiniArcPainter o) => o.progress != progress;
}
