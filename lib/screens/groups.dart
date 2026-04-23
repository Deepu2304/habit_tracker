import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/glass_widgets.dart';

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
            child: GlassBox(
              child: Icon(Icons.add_rounded, color: accent, size: 18),
            ),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GlassBox(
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
