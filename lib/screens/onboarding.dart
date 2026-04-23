import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme.dart';
import '../helpers.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/buttons.dart';
import 'results.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});
  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow>
    with SingleTickerProviderStateMixin {
  int _cur = 0;
  bool _trans = false;
  final Map<int, dynamic> _ans = {};
  late AnimationController _fc;
  late Animation<double> _fa;

  static const _qs = [
    {
      'q': 'What brings you to Habify?',
      'sub': 'We\'ll build your perfect habit plan',
      'type': 'single',
      'icon': '🌟',
      'options': [
        '💪 Get healthier',
        '🎯 Be more productive',
        '🧠 Build discipline',
        '🧘 Reduce stress',
        '🏆 Achieve a big goal',
        '✨ Better lifestyle',
      ],
    },
    {
      'q': 'How consistent have you been?',
      'sub': 'Honesty helps us help you better',
      'type': 'single',
      'icon': '📊',
      'options': [
        '😅 I always quit in a week',
        '📅 I manage a month or so',
        '👍 Fairly consistent',
        '🔥 Very disciplined',
      ],
    },
    {
      'q': 'How often do you procrastinate?',
      'sub': 'This shapes your reminder strategy',
      'type': 'single',
      'icon': '⏳',
      'options': ['😬 Almost always', '😐 Often', '🙂 Sometimes', '😎 Rarely'],
    },
    {
      'q': 'When do you usually wake up?',
      'sub': 'We\'ll schedule morning habits around this',
      'type': 'single',
      'icon': '🌅',
      'options': [
        '🌄 Before 6 AM',
        '☀️ 6–7 AM',
        '🌤 7–8 AM',
        '🌞 8–9 AM',
        '😴 After 9 AM',
      ],
    },
    {
      'q': 'When do you usually sleep?',
      'sub': 'No notifications after your bedtime',
      'type': 'single',
      'icon': '🌙',
      'options': [
        '🌙 Before 10 PM',
        '🌛 10–11 PM',
        '🌜 11 PM–12 AM',
        '🦉 After midnight',
      ],
    },
    {
      'q': 'What stops you from being consistent?',
      'sub': 'Select all that apply',
      'type': 'multi',
      'icon': '🚧',
      'options': [
        '😴 Laziness',
        '🧠 Just forgetting',
        '📉 No motivation',
        '⏰ Too busy',
        '😰 Overwhelmed',
        '👥 No accountability',
        '📱 Too many distractions',
        '💔 No support',
      ],
    },
    {
      'q': 'How physically active are you?',
      'sub': 'Sets your baseline fitness goals',
      'type': 'single',
      'icon': '🏃',
      'options': [
        '🛋 Not active at all',
        '🚶 Light walks occasionally',
        '🏃 Exercise 2–3x a week',
        '💪 Daily workout',
      ],
    },
    {
      'q': 'What motivation style works for you?',
      'sub': 'Your AI coach will speak this way',
      'type': 'single',
      'icon': '🧠',
      'options': [
        '🔥 Tough love — push me hard',
        '🤗 Gentle encouragement',
        '📊 Data & stats',
        '💬 Inspiring quotes',
      ],
    },
    {
      'q': 'How much free time do you have daily?',
      'sub': 'We won\'t overload your schedule',
      'type': 'single',
      'icon': '⏰',
      'options': [
        '⚡ Less than 30 min',
        '🕐 30–60 min',
        '🕑 1–2 hours',
        '🌿 More than 2 hours',
      ],
    },
    {
      'q': 'How committed are you right now?',
      'sub': 'Your honest answer makes Habify smarter',
      'type': 'single',
      'icon': '🚀',
      'options': [
        '👀 Just exploring',
        '🤔 Somewhat interested',
        '✅ Ready to try',
        '💪 Very committed',
        '🚀 All in — no excuses',
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _fc = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _fa = CurvedAnimation(parent: _fc, curve: Curves.easeInOut);
    _fc.value = 1.0;
  }

  @override
  void dispose() {
    _fc.dispose();
    super.dispose();
  }

  Future<void> _goTo(int i) async {
    if (_trans) return;
    _trans = true;
    await _fc.reverse();
    if (!mounted) return;
    setState(() => _cur = i);
    await Future.delayed(const Duration(milliseconds: 40));
    await _fc.forward();
    _trans = false;
  }

  void _sel(String opt) {
    final q = _qs[_cur];
    if (q['type'] == 'multi') {
      final cur = List<String>.from(_ans[_cur] ?? []);
      setState(() {
        cur.contains(opt) ? cur.remove(opt) : cur.add(opt);
        _ans[_cur] = cur;
      });
      SoundEngine().tap();
    } else {
      _ans[_cur] = opt;
      SoundEngine().tap();
      if (_cur < _qs.length - 1)
        _goTo(_cur + 1);
      else
        _finish();
    }
  }

  bool _isSel(String o) {
    final a = _ans[_cur];
    if (a is List) return a.contains(o);
    return a == o;
  }

  bool get _hasAns {
    final a = _ans[_cur];
    if (a == null) return false;
    if (a is List) return (a as List).isNotEmpty;
    return true;
  }

  void _finish() => Navigator.of(
    context,
  ).pushReplacement(fadeRoute(ResultsScreen(answers: Map.from(_ans))));

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;
    final q = _qs[_cur];
    final isMulti = q['type'] == 'multi';

    return Scaffold(
      backgroundColor: th.surface(dark),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: _cur > 0 ? () => _goTo(_cur - 1) : null,
                    child: AnimatedOpacity(
                      opacity: _cur > 0 ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: GlassBox(
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 14,
                          color: th.textSec(dark),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (_cur + 1) / _qs.length,
                        backgroundColor: accent.withOpacity(0.1),
                        valueColor: AlwaysStoppedAnimation(accent),
                        minHeight: 3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    '${_cur + 1}/${_qs.length}',
                    style: TextStyle(color: th.textSec(dark), fontSize: 12),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FadeTransition(
                opacity: _fa,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GlassBox(
                        width: 52,
                        height: 52,
                        radius: 16,
                        child: Text(
                          q['icon'] as String,
                          style: const TextStyle(fontSize: 26),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        q['q'] as String,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: th.textPri(dark),
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        q['sub'] as String,
                        style: TextStyle(fontSize: 14, color: th.textSec(dark)),
                      ),
                      if (isMulti) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFB347).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Select all that apply',
                            style: TextStyle(
                              color: Color(0xFFFFB347),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      ...(q['options'] as List<String>).map((opt) {
                        final sel = _isSel(opt);
                        return GestureDetector(
                          onTap: () => _sel(opt),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 10,
                                  sigmaY: 10,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 15,
                                  ),
                                  decoration: BoxDecoration(
                                    color: sel
                                        ? accent.withOpacity(0.12)
                                        : th.cardBg(dark),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: sel
                                          ? accent
                                          : th.glassBorder(dark),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          opt,
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: sel
                                                ? th.textPri(dark)
                                                : th.textSec(dark),
                                            fontWeight: sel
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                      AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 150,
                                        ),
                                        width: 22,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          color: sel
                                              ? accent
                                              : Colors.transparent,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: sel
                                                ? accent
                                                : th.divider(dark),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: sel
                                            ? const Icon(
                                                Icons.check_rounded,
                                                color: Colors.white,
                                                size: 13,
                                              )
                                            : null,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      if (isMulti && _hasAns) ...[
                        const SizedBox(height: 12),
                        PrimaryBtn(
                          label: _cur < _qs.length - 1
                              ? 'Continue →'
                              : 'Finish →',
                          onTap: () {
                            if (_cur < _qs.length - 1)
                              _goTo(_cur + 1);
                            else
                              _finish();
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
