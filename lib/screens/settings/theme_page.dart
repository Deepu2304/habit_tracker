import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../helpers.dart';
import '../../widgets/glass_widgets.dart';

class ThemePage extends StatefulWidget {
  const ThemePage({super.key});
  @override
  State<ThemePage> createState() => _ThemePageState();
}

class _ThemePageState extends State<ThemePage> {
  @override
  Widget build(BuildContext context) {
    final dark   = HabifyTheme().isDarkContext(context);
    final th     = HabifyTheme();
    final accent = th.accent;

    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: habifyAppBar(context, 'Theme'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Appearance modes
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Appearance', style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700, color: th.textPri(dark),
                )),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: _ModeBtn(
                    icon: Icons.wb_sunny_outlined, label: 'Light',
                    active: th.themeMode == AppThemeMode.light,
                    onTap: () { HabifyTheme().setThemeMode(AppThemeMode.light); setState(() {}); },
                  )),
                  const SizedBox(width: 10),
                  Expanded(child: _ModeBtn(
                    icon: Icons.nightlight_round, label: 'Dark',
                    active: th.themeMode == AppThemeMode.dark,
                    onTap: () { HabifyTheme().setThemeMode(AppThemeMode.dark); setState(() {}); },
                  )),
                  const SizedBox(width: 10),
                  Expanded(child: _ModeBtn(
                    icon: Icons.brightness_auto, label: 'Auto',
                    active: th.themeMode == AppThemeMode.auto,
                    onTap: () { HabifyTheme().setThemeMode(AppThemeMode.auto); setState(() {}); },
                  )),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Color picker
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Theme Color', style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700, color: th.textPri(dark),
                )),
                const SizedBox(height: 4),
                Text('Changes accent color throughout the app',
                  style: TextStyle(fontSize: 12, color: th.textSec(dark))),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 4, shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12, crossAxisSpacing: 12,
                  children: HabifyTheme.themeColors.map((c) {
                    final active = th.accent == c;
                    return GestureDetector(
                      onTap: () { SoundEngine().tap(); HabifyTheme().setAccent(c); setState(() {}); },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: c, shape: BoxShape.circle,
                          border: Border.all(
                            color: active ? th.textPri(dark) : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: active
                              ? [BoxShadow(color: c.withOpacity(0.5), blurRadius: 12, spreadRadius: 2)]
                              : [],
                        ),
                        child: active
                            ? const Icon(Icons.check_rounded, color: Colors.white, size: 22)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Preview
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Preview', style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700, color: th.textPri(dark),
                )),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: accent.withOpacity(0.3)),
                  ),
                  child: Row(children: [
                    const Text('🌿', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Morning Walk', style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600, color: th.textPri(dark),
                        )),
                        Text('5,000 steps', style: TextStyle(fontSize: 12, color: accent)),
                      ],
                    )),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: accent, borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text('Done', style: TextStyle(
                        fontSize: 13, color: Colors.white, fontWeight: FontWeight.w600,
                      )),
                    ),
                  ]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeBtn extends StatelessWidget {
  final IconData icon; final String label;
  final bool active; final VoidCallback onTap;
  const _ModeBtn({required this.icon, required this.label,
    required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dark   = HabifyTheme().isDarkContext(context);
    final accent = HabifyTheme().accent;
    final th     = HabifyTheme();
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? accent.withOpacity(0.12) : th.bg(dark),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? accent : Colors.transparent),
        ),
        child: Column(children: [
          Icon(icon, color: active ? accent : th.textSec(dark), size: 22),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(
            fontSize: 12,
            color: active ? accent : th.textSec(dark),
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
          )),
        ]),
      ),
    );
  }
}

// ── Widget Gallery ────────────────────────────────────────────────
class WidgetGalleryPage extends StatefulWidget {
  const WidgetGalleryPage({super.key});
  @override
  State<WidgetGalleryPage> createState() => _WidgetGalleryPageState();
}

class _WidgetGalleryPageState extends State<WidgetGalleryPage> {
  int _selected = 0;

  final List<Map<String, dynamic>> _widgets = [
    {'name': 'Steps Counter',   'icon': '👟', 'desc': 'Daily step count with ring progress'},
    {'name': 'Water Intake',    'icon': '💧', 'desc': 'Track hydration throughout the day'},
    {'name': 'Sleep Tracker',   'icon': '😴', 'desc': 'Sleep duration and quality score'},
    {'name': 'Calories',        'icon': '🔥', 'desc': 'Calories burned vs daily goal'},
    {'name': 'Mood Tracker',    'icon': '😊', 'desc': 'Daily mood log with emoji picker'},
    {'name': 'Streak Counter',  'icon': '🏆', 'desc': 'Current and best streak counter'},
    {'name': 'Weekly Progress', 'icon': '📊', 'desc': 'Bar chart of weekly habit completion'},
    {'name': 'Heart Rate',      'icon': '❤️', 'desc': 'Resting heart rate monitor'},
    {'name': 'Custom Widget',   'icon': '✨', 'desc': 'Build your own widget from scratch'},
  ];

  @override
  Widget build(BuildContext context) {
    final dark   = HabifyTheme().isDarkContext(context);
    final th     = HabifyTheme();
    final accent = th.accent;
    final w      = _widgets[_selected];

    return Scaffold(
      backgroundColor: th.bg(dark),
      appBar: habifyAppBar(context, 'Widget Gallery'),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: GlassCard(child: Column(children: [
            Text('Preview', style: TextStyle(fontSize: 13, color: th.textSec(dark))),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [accent.withOpacity(0.15), accent.withOpacity(0.05)],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: accent.withOpacity(0.2)),
              ),
              child: Row(children: [
                Text(w['icon'], style: const TextStyle(fontSize: 36)),
                const SizedBox(width: 16),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(w['name'], style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: th.textPri(dark),
                    )),
                    const SizedBox(height: 4),
                    Text(w['desc'], style: TextStyle(
                      fontSize: 12, color: th.textSec(dark),
                    )),
                    const SizedBox(height: 8),
                    ClipRRect(borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: 0.65,
                        backgroundColor: accent.withOpacity(0.15),
                        valueColor: AlwaysStoppedAnimation(accent),
                        minHeight: 6,
                      )),
                  ],
                )),
              ]),
            ),
            const SizedBox(height: 8),
          ])),
        ),
        Expanded(child: GridView.builder(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, crossAxisSpacing: 10,
            mainAxisSpacing: 10, childAspectRatio: 1,
          ),
          itemCount: _widgets.length,
          itemBuilder: (ctx, i) {
            final active = _selected == i;
            return GestureDetector(
              onTap: () { SoundEngine().tap(); setState(() => _selected = i); },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: active ? accent.withOpacity(0.12) : th.cardBg(dark),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: active ? accent : th.glassBorder(dark),
                    width: active ? 2 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_widgets[i]['icon'], style: const TextStyle(fontSize: 28)),
                    const SizedBox(height: 6),
                    Text(_widgets[i]['name'],
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                        color: active ? accent : th.textPri(dark)),
                      maxLines: 2),
                  ],
                ),
              ),
            );
          },
        )),
      ]),
    );
  }
}