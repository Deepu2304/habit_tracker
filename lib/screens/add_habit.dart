import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui';
import '../theme.dart';
import '../helpers.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/buttons.dart';

class AddHabitPage extends StatefulWidget {
  final Function(Map<String, dynamic>)? onSave;
  const AddHabitPage({super.key, this.onSave});
  @override
  State<AddHabitPage> createState() => _AddHabitPageState();
}

class _AddHabitPageState extends State<AddHabitPage>
    with TickerProviderStateMixin {
  // Basic info
  String _name = '';
  String _description = '';
  String _emoji = '⭐';
  Color _color = const Color(0xFF52C9A0);
  String _group = '';

  // Habit type
  String _habitType = 'Build'; // Build / Quit

  // Goal
  String _goalType =
      'Checkbox'; // Steps, Time, Water, Checkbox, Distance, Calories, Count, Pages, Custom
  double _goalValue = 1;
  String _goalUnit = 'done';
  String _goalPeriod = 'Day';

  // Schedule
  String _timeRange = 'Anytime';
  List<bool> _taskDays = List.filled(7, true);

  // Reminders
  bool _reminders = false;
  TimeOfDay _remTime = const TimeOfDay(hour: 9, minute: 0);
  String _ringtone = 'Default';
  String _remMsg = '';

  // Extra
  bool _showMemo = false;
  String _chartType = 'Bar';
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;

  // Controllers
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  final _goalCtrl = TextEditingController(text: '1');

  // Animation
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  static const _goalTypes = [
    {
      'type': 'Checkbox',
      'icon': '✅',
      'label': 'Checkbox',
      'unit': 'done',
      'hint': '1',
    },
    {
      'type': 'Steps',
      'icon': '👟',
      'label': 'Steps',
      'unit': 'steps',
      'hint': '10000',
    },
    {'type': 'Time', 'icon': '⏱', 'label': 'Time', 'unit': 'min', 'hint': '30'},
    {
      'type': 'Water',
      'icon': '💧',
      'label': 'Water',
      'unit': 'L',
      'hint': '2.5',
    },
    {
      'type': 'Distance',
      'icon': '📍',
      'label': 'Distance',
      'unit': 'km',
      'hint': '5',
    },
    {
      'type': 'Calories',
      'icon': '🔥',
      'label': 'Calories',
      'unit': 'kcal',
      'hint': '500',
    },
    {
      'type': 'Count',
      'icon': '🔢',
      'label': 'Count',
      'unit': 'times',
      'hint': '10',
    },
    {
      'type': 'Pages',
      'icon': '📖',
      'label': 'Pages',
      'unit': 'pages',
      'hint': '20',
    },
    {
      'type': 'Weight',
      'icon': '⚖️',
      'label': 'Weight',
      'unit': 'kg',
      'hint': '70',
    },
    {
      'type': 'Custom',
      'icon': '✨',
      'label': 'Custom',
      'unit': 'units',
      'hint': '1',
    },
  ];

  static const _colorPalette = [
    // Row 1
    Color(0xFFE57373),
    Color(0xFFBA68C8),
    Color(0xFFF06292),
    Color(0xFFFFD54F),
    Color(0xFF4DB6AC),
    // Row 2
    Color(0xFF1B5E20),
    Color(0xFFEC407A),
    Color(0xFF9575CD),
    Color(0xFFFFAB91),
    Color(0xFF90CAF9),
    Color(0xFF7986CB),
    // Row 3
    Color(0xFFC62828),
    Color(0xFF26A69A),
    Color(0xFFFF7043),
    Color(0xFFF8BBD9),
    Color(0xFF1A237E),
    Color(0xFFD4E157),
    // Row 4
    Color(0xFFF44336),
    Color(0xFFAD1457),
    Color(0xFFFFCC80),
    Color(0xFFFFCA28),
    Color(0xFF80DEEA),
    Color(0xFF80CBC4),
    // Row 5
    Color(0xFF1B5E20),
    Color(0xFF388E3C),
    Color(0xFFF9A825),
    Color(0xFFFDD835),
    Color(0xFF78909C),
    Color(0xFF69F0AE),
    // Row 6 — Habify defaults
    Color(0xFF52C9A0),
    Color(0xFF45B7D1),
    Color(0xFF7C5CFC),
    Color(0xFFFFB347),
    Color(0xFFE879A0),
    Color(0xFFB19CD9),
  ];

  static const _emojis = [
    '⭐',
    '🏃',
    '💧',
    '📚',
    '🧘',
    '🌙',
    '💪',
    '🎯',
    '🍎',
    '😴',
    '🏋️',
    '🚴',
    '🧗',
    '🤸',
    '🏊',
    '🚶',
    '🧠',
    '❤️',
    '🌿',
    '☕',
    '🎵',
    '✍️',
    '🙏',
    '💊',
    '🥗',
    '🍵',
    '📝',
    '🎨',
    '🌞',
    '💤',
  ];

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _msgCtrl.dispose();
    _goalCtrl.dispose();
    super.dispose();
  }

  void _setGoalType(String type) {
    final gt = _goalTypes.firstWhere((g) => g['type'] == type);
    setState(() {
      _goalType = type;
      _goalUnit = gt['unit'] as String;
      _goalCtrl.text = gt['hint'] as String;
      _goalValue = double.tryParse(gt['hint'] as String) ?? 1;
    });
  }

  void _save() {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a habit name'),
          backgroundColor: HabifyTheme().accent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }
    SoundEngine().complete();
    final habit = {
      'name': _nameCtrl.text.trim(),
      'emoji': _emoji,
      'color': _color,
      'type': _goalType.toLowerCase(),
      'goal': _goalValue,
      'unit': _goalUnit,
      'time': _timeRange == 'Anytime' ? 'Morning' : _timeRange,
      'streak': 0,
      'progress': 0.0,
      'done': false,
      'locked': 0.0,
    };
    widget.onSave?.call(habit);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;

    return Scaffold(
      backgroundColor: th.bg(dark),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SafeArea(
          child: Column(
            children: [
              // ── App bar ──────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        SoundEngine().nav();
                        Navigator.pop(context);
                      },
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: th.surface(dark),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: th.glassBorder(dark)),
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          color: th.textSec(dark),
                          size: 18,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          'New Habit',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: th.textPri(dark),
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _save,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Save',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Form ─────────────────────────────────────────
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // ── Identity card ─────────────────────────────
                    _section(
                      dark,
                      th,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Emoji picker
                            GestureDetector(
                              onTap: () => _showEmojiPicker(context, dark, th),
                              child: Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: _color.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: _color.withOpacity(0.3),
                                    width: 1.5,
                                    style: BorderStyle.solid,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    _emoji,
                                    style: const TextStyle(fontSize: 36),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                children: [
                                  // Name
                                  _inputField(
                                    ctrl: _nameCtrl,
                                    hint: 'Habit name',
                                    dark: dark,
                                    th: th,
                                    onChanged: (v) => setState(() => _name = v),
                                  ),
                                  const SizedBox(height: 10),
                                  // Description
                                  _inputField(
                                    ctrl: _descCtrl,
                                    hint: 'Description (Optional)',
                                    dark: dark,
                                    th: th,
                                    onChanged: (v) =>
                                        setState(() => _description = v),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        _divider(dark),
                        // Color
                        GestureDetector(
                          onTap: () => _showColorPicker(context, dark, th),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Text(
                                  'Color',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: th.textPri(dark),
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  width: 52,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: _color,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: th.textSec(dark),
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                        _divider(dark),
                        // Group
                        Row(
                          children: [
                            Text(
                              'Group',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: th.textPri(dark),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '(Optional)',
                              style: TextStyle(
                                fontSize: 13,
                                color: th.textSec(dark),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: th.textSec(dark),
                              size: 18,
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // ── Habit Type ────────────────────────────────
                    _section(
                      dark,
                      th,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Habit Type',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: th.textPri(dark),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: th.textSec(dark).withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '?',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: th.textSec(dark),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: 42,
                          decoration: BoxDecoration(
                            color: th.bg(dark),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: ['Build', 'Quit'].map((t) {
                              final active = _habitType == t;
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    SoundEngine().tap();
                                    setState(() => _habitType = t);
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    margin: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? accent
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: Text(
                                        t,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: active
                                              ? Colors.white
                                              : th.textSec(dark),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // ── Goal Type ─────────────────────────────────
                    _section(
                      dark,
                      th,
                      children: [
                        Text(
                          'Goal Type',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: th.textPri(dark),
                          ),
                        ),
                        const SizedBox(height: 14),
                        GridView.count(
                          crossAxisCount: 5,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 0.85,
                          children: _goalTypes.map((g) {
                            final active = _goalType == g['type'];
                            return GestureDetector(
                              onTap: () {
                                SoundEngine().tap();
                                _setGoalType(g['type'] as String);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                decoration: BoxDecoration(
                                  color: active
                                      ? accent.withOpacity(0.12)
                                      : th.bg(dark),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: active ? accent : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      g['icon'] as String,
                                      style: const TextStyle(fontSize: 20),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      g['label'] as String,
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w600,
                                        color: active
                                            ? accent
                                            : th.textSec(dark),
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // ── Goal Settings ─────────────────────────────
                    _section(
                      dark,
                      th,
                      children: [
                        _settingRow(dark, th, 'Goal Period', 'Day-Long'),
                        _divider(dark),
                        // Goal Value
                        Row(
                          children: [
                            Text(
                              'Goal Value',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: th.textPri(dark),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              width: 80,
                              decoration: BoxDecoration(
                                color: th.bg(dark),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: accent.withOpacity(0.3),
                                ),
                              ),
                              child: TextField(
                                controller: _goalCtrl,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: accent,
                                  decoration: TextDecoration.underline,
                                  decorationColor: accent,
                                ),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                ),
                                onChanged: (v) => setState(
                                  () => _goalValue = double.tryParse(v) ?? 1,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _goalUnit,
                              style: TextStyle(
                                fontSize: 14,
                                color: accent,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                                decorationColor: accent,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '/ Day',
                              style: TextStyle(
                                fontSize: 14,
                                color: th.textSec(dark),
                              ),
                            ),
                          ],
                        ),
                        if (_goalType != 'Checkbox')
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              '*Complete $_goalValue $_goalUnit each day',
                              style: TextStyle(
                                fontSize: 12,
                                color: accent.withOpacity(0.8),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        _divider(dark),
                        _settingRow(dark, th, 'Task Days', 'Every Day'),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // ── Time Range ────────────────────────────────
                    _section(
                      dark,
                      th,
                      children: [
                        Text(
                          'Time Range',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: th.textPri(dark),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children:
                              [
                                'Anytime',
                                'Morning',
                                'Afternoon',
                                'Evening',
                              ].map((t) {
                                final active = _timeRange == t;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: GestureDetector(
                                    onTap: () {
                                      SoundEngine().tap();
                                      setState(() => _timeRange = t);
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 180,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: active ? accent : th.bg(dark),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        t,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: active
                                              ? Colors.white
                                              : th.textSec(dark),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // ── Reminders ─────────────────────────────────
                    _section(
                      dark,
                      th,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Reminders',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: th.textPri(dark),
                              ),
                            ),
                            const Spacer(),
                            Switch(
                              value: _reminders,
                              onChanged: (v) {
                                SoundEngine().tap();
                                setState(() => _reminders = v);
                              },
                              activeColor: accent,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                          ],
                        ),
                        if (_reminders) ...[
                          _divider(dark),
                          Row(
                            children: [
                              Text(
                                'Time',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: th.textPri(dark),
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () async {
                                  final t = await showTimePicker(
                                    context: context,
                                    initialTime: _remTime,
                                  );
                                  if (t != null) setState(() => _remTime = t);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _remTime.format(context),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          _divider(dark),
                          _settingRow(dark, th, 'Ringtone', _ringtone),
                          _divider(dark),
                          TextField(
                            controller: _msgCtrl,
                            style: TextStyle(
                              fontSize: 14,
                              color: th.textPri(dark),
                            ),
                            decoration: InputDecoration(
                              hintText: 'Reminder message',
                              hintStyle: TextStyle(color: th.textSec(dark)),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: (v) => setState(() => _remMsg = v),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 14),

                    // ── Extra Settings ────────────────────────────
                    _section(
                      dark,
                      th,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Show memo after completion',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: th.textPri(dark),
                              ),
                            ),
                            const Spacer(),
                            Switch(
                              value: _showMemo,
                              onChanged: (v) {
                                SoundEngine().tap();
                                setState(() => _showMemo = v);
                              },
                              activeColor: accent,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                          ],
                        ),
                        _divider(dark),
                        // Chart Type
                        Row(
                          children: [
                            Text(
                              'Chart Type',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: th.textPri(dark),
                              ),
                            ),
                            const Spacer(),
                            ...[
                              {'type': 'Bar', 'icon': Icons.bar_chart_rounded},
                              {
                                'type': 'Line',
                                'icon': Icons.show_chart_rounded,
                              },
                            ].map((c) {
                              final active = _chartType == c['type'];
                              return GestureDetector(
                                onTap: () {
                                  SoundEngine().tap();
                                  setState(
                                    () => _chartType = c['type'] as String,
                                  );
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  margin: const EdgeInsets.only(left: 8),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: active ? accent : th.bg(dark),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    c['icon'] as IconData,
                                    color: active
                                        ? Colors.white
                                        : th.textSec(dark),
                                    size: 20,
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                        _divider(dark),
                        // Habit Term
                        Row(
                          children: [
                            Text(
                              'Habit Term',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: th.textPri(dark),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Start Date',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: th.textSec(dark),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${_startDate.year}-${_startDate.month.toString().padLeft(2, '0')}-${_startDate.day.toString().padLeft(2, '0')}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'End Date',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: th.textSec(dark),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'No End',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                      decoration: TextDecoration.underline,
                                      decorationColor: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Save button
                    PrimaryBtn(label: 'Save Habit', onTap: _save),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helper widgets ────────────────────────────────────────────
  Widget _section(bool dark, HabifyTheme th, {required List<Widget> children}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: th.cardBg(dark),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: th.glassBorder(dark)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController ctrl,
    required String hint,
    required bool dark,
    required HabifyTheme th,
    Function(String)? onChanged,
  }) => Container(
    decoration: BoxDecoration(
      color: th.bg(dark),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: th.glassBorder(dark)),
    ),
    child: TextField(
      controller: ctrl,
      style: TextStyle(fontSize: 15, color: th.textPri(dark)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: th.textSec(dark), fontSize: 14),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
      ),
      onChanged: onChanged,
    ),
  );

  Widget _divider(bool dark) => Container(
    height: 1,
    margin: const EdgeInsets.symmetric(vertical: 10),
    color: HabifyTheme().divider(dark),
  );

  Widget _settingRow(bool dark, HabifyTheme th, String label, String value) =>
      Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: th.textPri(dark),
            ),
          ),
          const Spacer(),
          Text(value, style: TextStyle(fontSize: 13, color: th.textSec(dark))),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded, color: th.textSec(dark), size: 18),
        ],
      );

  // ── Emoji Picker ───────────────────────────────────────────────
  void _showEmojiPicker(BuildContext context, bool dark, HabifyTheme th) {
    SoundEngine().tap();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: th.surface(dark).withOpacity(0.95),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Choose Emoji',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: th.textPri(dark),
                  ),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 6,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  children: _emojis
                      .map(
                        (e) => GestureDetector(
                          onTap: () {
                            SoundEngine().tap();
                            setState(() => _emoji = e);
                            Navigator.pop(context);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: _emoji == e
                                  ? _color.withOpacity(0.15)
                                  : th.bg(dark),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _emoji == e
                                    ? _color
                                    : Colors.transparent,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                e,
                                style: const TextStyle(fontSize: 26),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Color Picker ───────────────────────────────────────────────
  void _showColorPicker(BuildContext context, bool dark, HabifyTheme th) {
    SoundEngine().tap();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) => ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: th.surface(dark).withOpacity(0.95),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Choose Color',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: th.textPri(dark),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Color preview
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: _color,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _color.withOpacity(0.5),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(_emoji, style: const TextStyle(fontSize: 26)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Color grid
                  GridView.count(
                    crossAxisCount: 6,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    children: _colorPalette.map((c) {
                      final active = _color == c;
                      return GestureDetector(
                        onTap: () {
                          SoundEngine().tap();
                          setState(() => _color = c);
                          setSheetState(() {});
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: active
                                  ? th.textPri(dark)
                                  : Colors.transparent,
                              width: 3,
                            ),
                            boxShadow: active
                                ? [
                                    BoxShadow(
                                      color: c.withOpacity(0.5),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                  ]
                                : [],
                          ),
                          child: active
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 18,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  PrimaryBtn(
                    label: 'Done',
                    onTap: () {
                      SoundEngine().tap();
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
