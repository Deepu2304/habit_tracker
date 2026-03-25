import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../helpers.dart';
import '../../widgets/glass_widgets.dart';

class FAQsPage extends StatefulWidget {
  const FAQsPage({super.key});
  @override
  State<FAQsPage> createState() => _FAQsPageState();
}

class _FAQsPageState extends State<FAQsPage> {
  int _open = -1;
  static const _faqs = [
    {'q': 'How do streaks work?',         'a': 'Complete a habit every day to grow your streak. Miss a day and it resets. Use Vacation Mode to pause.'},
    {'q': 'Can I add custom habits?',     'a': 'Yes! Tap + on the home screen to add any habit with your own name, emoji, and goal.'},
    {'q': 'How does the AI coach work?',  'a': 'AI uses your onboarding answers to send personalized motivation messages.'},
    {'q': 'Will my data be saved?',       'a': 'Firebase sync coming in Phase 2. Currently saved locally on your device.'},
    {'q': 'How do I change the theme?',   'a': 'Settings → Theme → pick a color and Light/Dark/Auto mode.'},
    {'q': 'What are the filter options?', 'a': 'On home screen use Status (All/Unmet/Met) and Time (All/Morning/Afternoon/Evening) to filter habits.'},
  ];
  @override
  Widget build(BuildContext context) {
    final dark   = HabifyTheme().isDarkContext(context);
    final th     = HabifyTheme();
    final accent = th.accent;
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: habifyAppBar(context, 'FAQs'),
      body: ListView(padding: const EdgeInsets.all(20),
        children: List.generate(_faqs.length, (i) => GestureDetector(
          onTap: () { SoundEngine().tap(); setState(() => _open = _open == i ? -1 : i); },
          child: GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(_faqs[i]['q']!, style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w600, color: th.textPri(dark)))),
              Icon(_open == i ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                color: accent, size: 20),
            ]),
            if (_open == i) ...[
              const SizedBox(height: 10),
              Text(_faqs[i]['a']!, style: TextStyle(fontSize: 14, color: th.textSec(dark), height: 1.5)),
            ],
          ])),
        ))),
    );
  }
}