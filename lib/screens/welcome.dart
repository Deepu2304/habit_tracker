import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme.dart';
import '../helpers.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/buttons.dart';
import 'auth.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    final accent = th.accent;

    return Scaffold(
      backgroundColor: th.surface(dark),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const Spacer(flex: 2),
              ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: accent.withOpacity(0.3)),
                    ),
                    child: const Center(
                      child: Text('🌿', style: TextStyle(fontSize: 42)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Habify',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  color: th.textPri(dark),
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Act. Repeat. Become.',
                style: TextStyle(
                  fontSize: 15,
                  color: th.textSec(dark),
                  letterSpacing: 1,
                ),
              ),
              const Spacer(flex: 2),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  '🔥 Streaks',
                  '🧠 AI Coach',
                  '📊 Stats',
                  '💧 Smart Habits',
                  '🏃 Health',
                ].map((f) => GlassChip(label: f)).toList(),
              ),
              const Spacer(flex: 2),
              PrimaryBtn(
                label: 'Create Account',
                onTap: () =>
                    Navigator.push(context, slideUpRoute(const SignUpScreen())),
              ),
              const SizedBox(height: 12),
              OutlineBtn(
                label: 'I already have an account',
                onTap: () =>
                    Navigator.push(context, slideUpRoute(const LoginScreen())),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
