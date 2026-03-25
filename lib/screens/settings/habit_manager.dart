import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../helpers.dart';
import '../../widgets/glass_widgets.dart';
import '../../widgets/buttons.dart';
import '../../widgets/settings_tiles.dart';

class HabitManagerPage extends StatelessWidget {
  const HabitManagerPage({super.key});
  @override
  Widget build(BuildContext context) {
    final dark   = HabifyTheme().isDarkContext(context);
    final th     = HabifyTheme();
    final accent = th.accent;
    final habits = ['💧 Drink 2.5L water','🏃 Exercise 30 min','📚 Read 20 minutes','🧘 Meditate 10 min','🌙 Sleep by 11 PM'];
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: habifyAppBar(context, 'Habit Manager'),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        GlassCard(child: Column(children: habits.map((h) => STile(
          icon: Icons.drag_handle_rounded, label: h,
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.edit_outlined, color: accent, size: 18),
            const SizedBox(width: 12),
            const Icon(Icons.delete_outline_rounded, color: Color(0xFFFF6B6B), size: 18),
          ]),
        )).toList())),
        const SizedBox(height: 16),
        PrimaryBtn(label: '+ Add New Habit', onTap: () { SoundEngine().tap(); }),
      ]),
    );
  }
}