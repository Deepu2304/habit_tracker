import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../helpers.dart';
import '../../widgets/glass_widgets.dart';
import '../../widgets/buttons.dart';

class SharePage extends StatelessWidget {
  const SharePage({super.key});
  @override
  Widget build(BuildContext context) {
    final dark   = HabifyTheme().isDarkContext(context);
    final th     = HabifyTheme();
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: habifyAppBar(context, 'Share Habify'),
      body: Padding(padding: const EdgeInsets.all(20),
        child: GlassCard(child: Column(children: [
          const SizedBox(height: 24),
          const Text('🌿', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text('Share Habify', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: th.textPri(dark))),
          const SizedBox(height: 8),
          Text('Help others build better habits', style: TextStyle(fontSize: 14, color: th.textSec(dark))),
          const SizedBox(height: 24),
          PrimaryBtn(label: 'Share the App 🚀', onTap: () { SoundEngine().tap(); }),
          const SizedBox(height: 12),
          OutlineBtn(label: 'Copy Link', onTap: () { SoundEngine().tap(); }),
          const SizedBox(height: 8),
        ]))),
    );
  }
}