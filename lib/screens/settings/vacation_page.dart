import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../helpers.dart';
import '../../widgets/glass_widgets.dart';
import '../../widgets/settings_tiles.dart';

class VacationPage extends StatefulWidget {
  const VacationPage({super.key});
  @override
  State<VacationPage> createState() => _VacationPageState();
}

class _VacationPageState extends State<VacationPage> {
  bool _enabled = false;
  @override
  Widget build(BuildContext context) {
    final dark   = HabifyTheme().isDarkContext(context);
    final th     = HabifyTheme();
    final accent = th.accent;
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: habifyAppBar(context, 'Vacation Mode'),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        GlassCard(child: Column(children: [
          STile(icon: Icons.beach_access_outlined, label: 'Enable Vacation Mode',
            trailing: Switch(value: _enabled, onChanged: (v) { SoundEngine().tap(); setState(() => _enabled = v); },
              activeColor: accent, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap)),
          if (_enabled) ...[
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text('Streaks paused and no reminders will be sent.',
                style: TextStyle(fontSize: 13, color: th.textSec(dark), height: 1.5))),
            STile(icon: Icons.date_range_outlined, label: 'Start Date',
              trailing: Text('Today', style: TextStyle(color: accent, fontSize: 13))),
            STile(icon: Icons.event_outlined, label: 'End Date',
              trailing: Text('Pick date', style: TextStyle(color: accent, fontSize: 13))),
          ],
        ])),
        if (!_enabled) Center(child: Padding(padding: const EdgeInsets.only(top: 60),
          child: Column(children: [
            const Text('🏖', style: TextStyle(fontSize: 60)),
            const SizedBox(height: 16),
            Text('Take a break without\nbreaking your streaks.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: th.textSec(dark), height: 1.5)),
          ]))),
      ]),
    );
  }
}