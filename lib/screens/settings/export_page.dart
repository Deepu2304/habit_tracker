import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../helpers.dart';
import '../../widgets/glass_widgets.dart';
import '../../widgets/settings_tiles.dart';

class ExportPage extends StatelessWidget {
  const ExportPage({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th   = HabifyTheme();
    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: habifyAppBar(context, 'Export Data'),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        GlassCard(child: Column(children: [
          STile(icon: Icons.table_chart_outlined,    label: 'Export as CSV',  onTap: () { SoundEngine().tap(); }),
          STile(icon: Icons.picture_as_pdf_outlined, label: 'Export as PDF',  onTap: () { SoundEngine().tap(); }),
          STile(icon: Icons.file_copy_outlined,      label: 'Export as JSON', onTap: () { SoundEngine().tap(); }),
        ])),
      ]),
    );
  }
}