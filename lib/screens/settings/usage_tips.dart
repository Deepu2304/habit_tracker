import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../helpers.dart';
import '../../widgets/glass_widgets.dart';

class UsageTipsPage extends StatelessWidget {
  const UsageTipsPage({super.key});
  static const _tips = [
    {'icon': '👆', 'title': 'Tap to complete',   'desc': 'Tap any habit card to instantly mark it 100% done.'},
    {'icon': '👉', 'title': 'Swipe to progress', 'desc': 'Swipe slowly for partial progress. Fast swipe = instant complete.'},
    {'icon': '🔥', 'title': 'Build streaks',     'desc': 'Complete habits every day. Don\'t break the chain!'},
    {'icon': '🧠', 'title': 'AI Coach',          'desc': 'Tap 💡 on home for personalized AI suggestions.'},
    {'icon': '📊', 'title': 'Track progress',    'desc': 'Visit Stats tab for monthly rate, best streaks, and more.'},
    {'icon': '🎨', 'title': 'Personalize',       'desc': 'Settings → Theme to change color and Light/Dark/Auto mode.'},
  ];
  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th   = HabifyTheme();
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: habifyAppBar(context, 'Usage Tips'),
      body: ListView(padding: const EdgeInsets.all(20),
        children: _tips.map((t) => GlassCard(child: Row(children: [
          Text(t['icon']!, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t['title']!, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: th.textPri(dark))),
            const SizedBox(height: 4),
            Text(t['desc']!, style: TextStyle(fontSize: 13, color: th.textSec(dark), height: 1.5)),
          ])),
        ]))).toList()),
    );
  }
}