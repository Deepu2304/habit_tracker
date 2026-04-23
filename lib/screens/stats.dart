import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui';
import '../theme.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/settings_tiles.dart';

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
                GlassBox(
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
                GlassBox(
                  child: Icon(Icons.add_rounded, color: accent, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Calendar
            GlassCard(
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

            // Ring + stats
            GlassCard(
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
                      StatTile(
                        icon: '🏅',
                        label: 'Best Streaks',
                        value: '0',
                        unit: 'Day',
                        color: const Color(0xFFFFB347),
                      ),
                      StatTile(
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
                      StatTile(
                        icon: '✅',
                        label: 'Habits Done',
                        value: '0',
                        unit: '',
                        color: const Color(0xFF4ECDC4),
                      ),
                      StatTile(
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
