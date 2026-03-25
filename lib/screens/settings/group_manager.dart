import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../helpers.dart';
import '../../widgets/buttons.dart';

class GroupManagerPage extends StatelessWidget {
  const GroupManagerPage({super.key});
  @override
  Widget build(BuildContext context) {
    final dark   = HabifyTheme().isDarkContext(context);
    final th     = HabifyTheme();
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: habifyAppBar(context, 'Group Manager'),
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Text('👥', style: TextStyle(fontSize: 60)),
        const SizedBox(height: 16),
        Text('No groups yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: th.textPri(dark))),
        const SizedBox(height: 8),
        Text('Create accountability groups', style: TextStyle(fontSize: 14, color: th.textSec(dark))),
        const SizedBox(height: 24),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
          child: PrimaryBtn(label: 'Create Group', onTap: () { SoundEngine().tap(); })),
      ])),
    );
  }
}