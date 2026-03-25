import 'package:flutter/material.dart';
import 'dart:ui';
import '../../theme.dart';
import '../../helpers.dart';
import '../../widgets/glass_widgets.dart';
import '../../widgets/buttons.dart';
import '../../widgets/settings_tiles.dart';
import 'theme_page.dart';
import 'habit_manager.dart';
import 'notifications_page.dart';
import 'vacation_page.dart';
import 'export_page.dart';
import 'group_manager.dart';
import 'page_function.dart';
import 'usage_tips.dart';
import 'faqs_page.dart';
import 'contact_page.dart';
import 'share_page.dart';
import '../health.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _safetyLock = false, _appBadge = false, _confetti = true, _sound = true;
  String _weekBar = 'Last 7 days';

  void _go(BuildContext ctx, Widget page) {
    SoundEngine().nav();
    Navigator.push(ctx, slideRightRoute(page));
  }

  @override
  Widget build(BuildContext context) {
    final dark   = HabifyTheme().isDarkContext(context);
    final th     = HabifyTheme();
    final accent = th.accent;

    return Scaffold(
      backgroundColor: th.bg(dark),
      body: ListView(
        children: [
          // Profile header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: th.headerGradient(dark),
              ),
            ),
            child: Row(
              children: [
                ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      width: 60, height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        shape: BoxShape.circle,
                        border: Border.all(color: accent.withOpacity(0.5), width: 2),
                      ),
                      child: const Center(child: Text('😊', style: TextStyle(fontSize: 28))),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Flexible(child: Text(th.userName, style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800,
                          color: th.textPri(dark),
                        ), overflow: TextOverflow.ellipsis)),
                        const SizedBox(width: 8),
                        Icon(Icons.edit_outlined, size: 16, color: accent),
                      ]),
                      Text(th.userEmail,
                          style: TextStyle(fontSize: 13, color: th.textSec(dark))),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _go(context, const HealthDashboard()),
                  child: GlassBox(
                      child: const Text('❤️', style: TextStyle(fontSize: 18))),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          SGroup(title: 'App', items: [
            STile(icon: Icons.list_alt_rounded,    label: 'Habit Manager',   onTap: () => _go(context, const HabitManagerPage())),
            STile(icon: Icons.palette_outlined,    label: 'Theme',           onTap: () => _go(context, const ThemePage())),
            STile(icon: Icons.widgets_outlined,    label: 'Widget Gallery',  onTap: () => _go(context, const WidgetGalleryPage())),
            STile(icon: Icons.tune_rounded,        label: 'Page & Function', onTap: () => _go(context, const PageFunctionPage())),
            STile(icon: Icons.cloud_sync_outlined, label: 'iCloud Sync',
              trailing: Text('Disabled', style: TextStyle(color: accent, fontSize: 13))),
          ]),

          SGroup(title: 'Preferences', items: [
            STile(icon: Icons.language_rounded,     label: 'Language',
              trailing: const Text('English', style: TextStyle(color: Color(0xFF8E9E98), fontSize: 13))),
            STile(icon: Icons.lock_outline_rounded, label: 'Safety Lock',
              trailing: Switch(value: _safetyLock,
                onChanged: (v) { SoundEngine().tap(); setState(() => _safetyLock = v); },
                activeColor: accent, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap)),
            STile(icon: Icons.upload_outlined,      label: 'Export Data',    onTap: () => _go(context, const ExportPage())),
            STile(icon: Icons.group_work_outlined,  label: 'Group Manager',  onTap: () => _go(context, const GroupManagerPage())),
          ]),

          SGroup(title: 'Display', items: [
            STile(icon: Icons.view_week_outlined, label: 'Home Week Bar',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: ['Last 7 days', 'This Week'].map((o) {
                  final active = _weekBar == o;
                  return GestureDetector(
                    onTap: () { SoundEngine().tap(); setState(() => _weekBar = o); },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(left: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: active ? accent : th.bg(dark),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(o, style: TextStyle(
                        fontSize: 11,
                        color: active ? Colors.white : th.textSec(dark),
                        fontWeight: FontWeight.w500,
                      )),
                    ),
                  );
                }).toList(),
              ),
            ),
            STile(icon: Icons.notifications_none_rounded, label: 'App Badge',
              trailing: Switch(value: _appBadge,
                onChanged: (v) { SoundEngine().tap(); setState(() => _appBadge = v); },
                activeColor: accent, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap)),
            STile(icon: Icons.celebration_outlined, label: 'Confetti Animation',
              trailing: Switch(value: _confetti,
                onChanged: (v) { SoundEngine().tap(); setState(() => _confetti = v); },
                activeColor: accent, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap)),
            STile(icon: Icons.volume_up_outlined, label: 'Sound',
              trailing: Switch(value: _sound,
                onChanged: (v) {
                  SoundEngine().tap(); setState(() => _sound = v);
                  SoundEngine().enabled = v;
                },
                activeColor: accent, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap)),
            STile(icon: Icons.calendar_today_outlined, label: 'Start of Week',
              trailing: const Text('Monday', style: TextStyle(color: Color(0xFF8E9E98), fontSize: 13))),
            STile(icon: Icons.schedule_rounded, label: 'Daily Reset Time',
              trailing: const Text('00:00 am', style: TextStyle(color: Color(0xFF8E9E98), fontSize: 13))),
          ]),

          SGroup(title: 'Notifications', items: [
            STile(icon: Icons.notifications_active_outlined, label: 'Daily Notification', onTap: () => _go(context, const NotificationsPage())),
            STile(icon: Icons.beach_access_outlined,         label: 'Vacation Mode',      onTap: () => _go(context, const VacationPage())),
            STile(icon: Icons.touch_app_outlined,            label: 'Tap on Notification',
              trailing: const Text('Open habit page', style: TextStyle(color: Color(0xFF8E9E98), fontSize: 12))),
          ]),

          SGroup(title: 'About', items: [
            STile(icon: Icons.help_outline_rounded,  label: 'Usage Tips',    onTap: () => _go(context, const UsageTipsPage())),
            STile(icon: Icons.quiz_outlined,         label: 'FAQs',         onTap: () => _go(context, const FAQsPage())),
            STile(icon: Icons.mail_outline_rounded,  label: 'Contact Us',   onTap: () => _go(context, const ContactPage())),
            STile(icon: Icons.share_outlined,        label: 'Share',        onTap: () => _go(context, const SharePage())),
            STile(icon: Icons.star_outline_rounded,  label: 'Review & Support',
              trailing: const Text('V 1.0.0', style: TextStyle(color: Color(0xFF8E9E98), fontSize: 12))),
          ]),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Row(children: [
              Expanded(child: DangerBtn(label: 'Reset App', color: const Color(0xFFFF6B6B), onTap: () {})),
              const SizedBox(width: 12),
              Expanded(child: DangerBtn(label: 'Fix Stats',  color: const Color(0xFFFFB347), onTap: () {})),
            ]),
          ),
        ],
      ),
    );
  }
}