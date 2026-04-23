import 'package:flutter/material.dart';
import '../theme.dart';
import '../helpers.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/buttons.dart';
import '../widgets/settings_tiles.dart';
import 'nav_shell.dart';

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
                  builder: (_, __) => GlassCard(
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
                    DotLegend(
                      color: Colors.grey.withOpacity(0.4),
                      label: 'You today',
                    ),
                    const SizedBox(width: 20),
                    DotLegend(color: accent, label: 'After 30 days'),
                  ],
                ),
                const SizedBox(height: 16),
                AnimatedBuilder(
                  animation: _bar,
                  builder: (_, __) => Column(
                    children: c.keys
                        .map(
                          (k) => StatBar(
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
                PrimaryBtn(
                  label: "Let's build your habits →",
                  onTap: () => Navigator.of(context).pushAndRemoveUntil(
                    fadeRoute(const NavShell()),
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
