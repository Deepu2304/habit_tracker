import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme.dart';
import '../widgets/buttons.dart';

class AddHabitPage extends StatefulWidget {
  final Function(Map<String, dynamic>)? onSave;
  const AddHabitPage({super.key, this.onSave});
  @override
  State<AddHabitPage> createState() => _AddHabitPageState();
}

class _AddHabitPageState extends State<AddHabitPage>
    with TickerProviderStateMixin {
  String _emoji = '⭐';
  Color _color = const Color(0xFF52C9A0);
  String _habitType = 'Build';
  String _goalType = 'Checkbox';
  String _goalUnit = 'done';
  double _goalValue = 1;
  String _timeRange = 'Anytime';
  bool _reminders = false;
  bool _showMemo = false;
  String _chartType = 'Bar';
  final DateTime _startDate = DateTime.now();

  TimeOfDay _remTime = const TimeOfDay(hour: 9, minute: 0);

  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _goalCtrl = TextEditingController(text: '1');
  final _msgCtrl = TextEditingController();

  late AnimationController _pageCtrl;
  late Animation<double> _pageFade;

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

  static const _colorPalette = [
    Color(0xFF52C9A0),
    Color(0xFF45B7D1),
    Color(0xFF7C5CFC),
    Color(0xFFFFB347),
    Color(0xFFE879A0),
    Color(0xFFB19CD9),
    Color(0xFFE57373),
    Color(0xFFBA68C8),
    Color(0xFFF06292),
    Color(0xFFFFD54F),
    Color(0xFF4DB6AC),
    Color(0xFF1B5E20),
    Color(0xFFEC407A),
    Color(0xFF9575CD),
    Color(0xFFFFAB91),
    Color(0xFF90CAF9),
    Color(0xFF7986CB),
    Color(0xFFC62828),
    Color(0xFF26A69A),
    Color(0xFFFF7043),
    Color(0xFF1A237E),
    Color(0xFFD4E157),
    Color(0xFFF44336),
    Color(0xFFAD1457),
    Color(0xFFFFCC80),
    Color(0xFFFFCA28),
    Color(0xFF80DEEA),
    Color(0xFF388E3C),
    Color(0xFFF9A825),
    Color(0xFF69F0AE),
    Color(0xFF6BCB77),
    Color(0xFF4ECDC4),
    Color(0xFFFF8C42),
    Color(0xFF78909C),
    Color(0xFFFF6B9D),
    Color(0xFF6B8FCD),
  ];

  @override
  void initState() {
    super.initState();
    _pageCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _pageFade = CurvedAnimation(parent: _pageCtrl, curve: Curves.easeOut);
    _pageCtrl.forward();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _goalCtrl.dispose();
    _msgCtrl.dispose();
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

  Color get _pageBg {
    final dark = HabifyTheme().isDarkContext(context);
    return dark
        ? Color.lerp(const Color(0xFF0F1117), _color, 0.08)!
        : Color.lerp(const Color(0xFFF0F7F4), _color, 0.06)!;
  }

  Color get _cardBg {
    final dark = HabifyTheme().isDarkContext(context);
    return dark
        ? Color.lerp(const Color(0xFF1E2535), _color, 0.07)!
        : Color.lerp(Colors.white, _color, 0.04)!;
  }

  void _save() {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a habit name'),
          backgroundColor: _color,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }
    SoundEngine().complete();
    widget.onSave?.call({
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
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();

    return Scaffold(
      backgroundColor: _pageBg,
      body: FadeTransition(
        opacity: _pageFade,
        child: SafeArea(
          child: Column(
            children: [
              // App bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        SoundEngine().nav();
                        Navigator.pop(context);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: _color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _color.withOpacity(0.3)),
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          color: _color,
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
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _color,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: _color.withOpacity(0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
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

              // Form
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Identity
                    _sec(
                      dark,
                      th,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () => _showEmojiPicker(context, dark, th),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: _color.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: _color.withOpacity(0.35),
                                    width: 1.5,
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
                                  _input(
                                    ctrl: _nameCtrl,
                                    hint: 'Habit name',
                                    dark: dark,
                                    th: th,
                                  ),
                                  const SizedBox(height: 10),
                                  _input(
                                    ctrl: _descCtrl,
                                    hint: 'Description (Optional)',
                                    dark: dark,
                                    th: th,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        _div(dark),
                        GestureDetector(
                          onTap: () => _showColorPicker(context, dark, th),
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
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: 56,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: _color,
                                  borderRadius: BorderRadius.circular(13),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _color.withOpacity(0.4),
                                      blurRadius: 8,
                                    ),
                                  ],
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
                        _div(dark),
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

                    const SizedBox(height: 12),

                    // Habit Type
                    _sec(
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
                            color: _color.withOpacity(0.08),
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
                                          ? _color
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: active
                                          ? [
                                              BoxShadow(
                                                color: _color.withOpacity(0.3),
                                                blurRadius: 6,
                                                offset: const Offset(0, 2),
                                              ),
                                            ]
                                          : [],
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

                    const SizedBox(height: 12),

                    // Goal Type
                    _sec(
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
                                      ? _color.withOpacity(0.15)
                                      : _color.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: active ? _color : Colors.transparent,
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
                                            ? _color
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

                    const SizedBox(height: 12),

                    // Goal Settings
                    _sec(
                      dark,
                      th,
                      children: [
                        _row(dark, th, 'Goal Period', 'Day-Long'),
                        _div(dark),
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
                                color: _color.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _color.withOpacity(0.3),
                                ),
                              ),
                              child: TextField(
                                controller: _goalCtrl,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: _color,
                                  decoration: TextDecoration.underline,
                                  decorationColor: _color,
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
                                color: _color,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                                decorationColor: _color,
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
                                color: _color.withOpacity(0.8),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        _div(dark),
                        _row(dark, th, 'Task Days', 'Every Day'),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Time Range
                    _sec(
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
                        Wrap(
                          spacing: 8,
                          children:
                              [
                                'Anytime',
                                'Morning',
                                'Afternoon',
                                'Evening',
                              ].map((t) {
                                final active = _timeRange == t;
                                return GestureDetector(
                                  onTap: () {
                                    SoundEngine().tap();
                                    setState(() => _timeRange = t);
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? _color
                                          : _color.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: active
                                          ? [
                                              BoxShadow(
                                                color: _color.withOpacity(0.3),
                                                blurRadius: 6,
                                                offset: const Offset(0, 2),
                                              ),
                                            ]
                                          : [],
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
                                );
                              }).toList(),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Reminders
                    _sec(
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
                              activeColor: _color,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                          ],
                        ),
                        if (_reminders) ...[
                          _div(dark),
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
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _color,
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
                          _div(dark),
                          _row(dark, th, 'Ringtone', 'Default'),
                          _div(dark),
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
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Extra
                    _sec(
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
                              activeColor: _color,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                          ],
                        ),
                        _div(dark),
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
                              {'t': 'Bar', 'i': Icons.bar_chart_rounded},
                              {'t': 'Line', 'i': Icons.show_chart_rounded},
                            ].map((c) {
                              final active = _chartType == c['t'];
                              return GestureDetector(
                                onTap: () {
                                  SoundEngine().tap();
                                  setState(() => _chartType = c['t'] as String);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  margin: const EdgeInsets.only(left: 8),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? _color
                                        : _color.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    c['i'] as IconData,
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
                        _div(dark),
                        Text(
                          'Habit Term',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: th.textPri(dark),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _dateChip(
                              'Start Date',
                              '${_startDate.year}-'
                                  '${_startDate.month.toString().padLeft(2, '0')}-'
                                  '${_startDate.day.toString().padLeft(2, '0')}',
                            ),
                            const Spacer(),
                            _dateChip('End Date', 'No End'),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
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

  // ── Helpers ───────────────────────────────────────────────────
  Widget _sec(bool dark, HabifyTheme th, {required List<Widget> children}) =>
      ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _color.withOpacity(0.18)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      );

  Widget _input({
    required TextEditingController ctrl,
    required String hint,
    required bool dark,
    required HabifyTheme th,
  }) => Container(
    decoration: BoxDecoration(
      color: _color.withOpacity(0.06),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: _color.withOpacity(0.18)),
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
    ),
  );

  Widget _div(bool dark) => Container(
    height: 1,
    margin: const EdgeInsets.symmetric(vertical: 10),
    color: _color.withOpacity(0.12),
  );

  Widget _row(bool dark, HabifyTheme th, String label, String value) => Row(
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

  Widget _dateChip(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(fontSize: 12, color: _color.withOpacity(0.7)),
      ),
      const SizedBox(height: 4),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: _color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: _color.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    ],
  );

  // ── Emoji Picker ──────────────────────────────────────────────
  void _showEmojiPicker(BuildContext ctx, bool dark, HabifyTheme th) {
    SoundEngine().tap();
    showModalBottomSheet(
      context: ctx,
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
                            Navigator.pop(ctx);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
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

  // ── Color Picker ──────────────────────────────────────────────
  void _showColorPicker(BuildContext ctx, bool dark, HabifyTheme th) {
    SoundEngine().tap();
    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (sCtx, setS) => ClipRRect(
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
                  const SizedBox(height: 14),
                  // Preview
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: _color,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _color.withOpacity(0.5),
                          blurRadius: 20,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(_emoji, style: const TextStyle(fontSize: 30)),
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
                          setS(() {});
                        },
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(
                            begin: active ? 1.0 : 0.9,
                            end: active ? 1.15 : 1.0,
                          ),
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.elasticOut,
                          builder: (_, v, child) =>
                              Transform.scale(scale: v, child: child),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: active
                                    ? Colors.white
                                    : Colors.transparent,
                                width: 3,
                              ),
                              boxShadow: active
                                  ? [
                                      BoxShadow(
                                        color: c.withOpacity(0.55),
                                        blurRadius: 10,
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
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () {
                      SoundEngine().tap();
                      Navigator.pop(ctx);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: double.infinity,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _color,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: _color.withOpacity(0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'Done',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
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
