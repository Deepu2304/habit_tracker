import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../helpers.dart';
import '../../widgets/glass_widgets.dart';
import '../../widgets/settings_tiles.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});
  @override
  Widget build(BuildContext context) {
    final dark   = HabifyTheme().isDarkContext(context);
    final th     = HabifyTheme();
    final accent = th.accent;
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: habifyAppBar(context, 'Contact Us'),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        GlassCard(child: Column(children: [
          STile(icon: Icons.mail_outline_rounded,        label: 'Email Support',
            trailing: Text('support@habify.app', style: TextStyle(color: accent, fontSize: 12))),
          STile(icon: Icons.chat_bubble_outline_rounded, label: 'Live Chat',        onTap: () { SoundEngine().tap(); }),
          STile(icon: Icons.bug_report_outlined,         label: 'Report a Bug',    onTap: () { SoundEngine().tap(); }),
          STile(icon: Icons.lightbulb_outline_rounded,   label: 'Suggest Feature', onTap: () { SoundEngine().tap(); }),
        ])),
      ]),
    );
  }
}