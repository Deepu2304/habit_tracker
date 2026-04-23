import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui';
import '../theme.dart';
import '../helpers.dart';
import '../widgets/glass_widgets.dart';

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
      appBar: habifyAppBar(context, 'Health'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title + pulse heart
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

            // Steps hero card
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
                  icon: '🏆',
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
            _buildGlassSection(
              dark: dark,
              th: th,
              accent: accent,
              title: 'How are you feeling?',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ['😴', '😔', '😐', '🙂', '😄']
                    .map(
                      (e) => GestureDetector(
                        onTap: () {
                          SoundEngine().tap();
                        },
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.1),
                            shape: BoxShape.circle,
                            border: Border.all(color: accent.withOpacity(0.2)),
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
            ),
            const SizedBox(height: 12),

            // Weekly bar chart
            _buildGlassSection(
              dark: dark,
              th: th,
              accent: accent,
              title: 'Weekly Activity',
              child: Row(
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
                              color: isToday ? accent : accent.withOpacity(0.3),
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassSection({
    required bool dark,
    required HabifyTheme th,
    required Color accent,
    required String title,
    required Widget child,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: th.cardBg(dark),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: th.glassBorder(dark)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: th.textPri(dark),
                ),
              ),
              const SizedBox(height: 14),
              child,
            ],
          ),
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
