import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../helpers.dart';
import '../../widgets/glass_widgets.dart';
import '../../widgets/settings_tiles.dart';

class PageFunctionPage extends StatefulWidget {
  const PageFunctionPage({super.key});
  @override
  State<PageFunctionPage> createState() => _PageFunctionPageState();
}

class _PageFunctionPageState extends State<PageFunctionPage> {
  final Map<String, bool> _tabs = {'Home': true, 'Stats': true, 'Groups': true, 'Tracker': true};
  @override
  Widget build(BuildContext context) {
    final dark   = HabifyTheme().isDarkContext(context);
    final th     = HabifyTheme();
    final accent = th.accent;
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: habifyAppBar(context, 'Page & Function'),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Show / Hide Tabs', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: th.textPri(dark))),
          const SizedBox(height: 12),
          ..._tabs.entries.map((e) => STile(
            icon: Icons.tab_outlined, label: e.key,
            trailing: Switch(value: e.value, onChanged: (v) { SoundEngine().tap(); setState(() => _tabs[e.key] = v); },
              activeColor: accent, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
          )),
        ])),
      ]),
    );
  }
}