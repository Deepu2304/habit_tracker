import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../helpers.dart';
import '../../widgets/glass_widgets.dart';
import '../../widgets/settings_tiles.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool _daily = true, _reminders = true, _achievements = true;
  TimeOfDay _time = const TimeOfDay(hour: 8, minute: 0);

  @override
  Widget build(BuildContext context) {
    final dark   = HabifyTheme().isDarkContext(context);
    final th     = HabifyTheme();
    final accent = th.accent;
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: habifyAppBar(context, 'Notifications'),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        GlassCard(child: Column(children: [
          STile(icon: Icons.notifications_active_outlined, label: 'Daily Reminder',
            trailing: Switch(value: _daily, onChanged: (v) { SoundEngine().tap(); setState(() => _daily = v); },
              activeColor: accent, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap)),
          STile(icon: Icons.alarm_outlined, label: 'Reminder Time',
            trailing: GestureDetector(
              onTap: () async {
                final t = await showTimePicker(context: context, initialTime: _time);
                if (t != null) setState(() => _time = t);
              },
              child: Text(_time.format(context), style: TextStyle(
                color: accent, fontSize: 13, fontWeight: FontWeight.w500)),
            )),
          STile(icon: Icons.emoji_events_outlined, label: 'Achievement Alerts',
            trailing: Switch(value: _achievements, onChanged: (v) { SoundEngine().tap(); setState(() => _achievements = v); },
              activeColor: accent, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap)),
          STile(icon: Icons.repeat_outlined, label: 'Habit Reminders',
            trailing: Switch(value: _reminders, onChanged: (v) { SoundEngine().tap(); setState(() => _reminders = v); },
              activeColor: accent, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap)),
        ])),
      ]),
    );
  }
}