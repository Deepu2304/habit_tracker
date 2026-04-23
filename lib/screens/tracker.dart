import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/settings_tiles.dart';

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
            GlassCard(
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
                        MiniStat(value: '89%', label: 'Met', color: accent),
                        MiniStat(
                          value: '3d',
                          label: 'Best Day',
                          color: const Color(0xFF45B7D1),
                        ),
                        MiniStat(
                          value: '50',
                          label: 'Total Done',
                          color: const Color(0xFF4ECDC4),
                        ),
                        MiniStat(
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
