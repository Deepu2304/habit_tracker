import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? margin;
  const GlassCard({super.key, required this.child, this.margin});

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th   = HabifyTheme();
    return Container(
      margin: margin ?? const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: th.cardBg(dark),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: th.glassBorder(dark)),
              boxShadow: [BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 12, offset: const Offset(0, 2),
              )],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class GlassBox extends StatelessWidget {
  final Widget child;
  final double? width, height;
  final double radius;
  const GlassBox({super.key, required this.child, this.width, this.height, this.radius = 12});

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th   = HabifyTheme();
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: width ?? 36, height: height ?? 36,
          decoration: BoxDecoration(
            color: th.surface(dark).withOpacity(0.7),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: th.glassBorder(dark)),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class GlassChip extends StatelessWidget {
  final String label;
  const GlassChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final accent = HabifyTheme().accent;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent.withOpacity(0.2)),
          ),
          child: Text(label, style: TextStyle(
            fontSize: 13, color: accent, fontWeight: FontWeight.w500,
          )),
        ),
      ),
    );
  }
}

class GlassChipBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const GlassChipBtn({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = HabifyTheme().accent;
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Text(label, style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14,
                )),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HabifyFilterChip extends StatelessWidget  {
  final String label;
  final bool active;
  final Color accent;
  final VoidCallback onTap;
  const HabifyFilterChip({super.key, required this.label, required this.active,
    required this.accent, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th   = HabifyTheme();
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? accent : (dark ? Colors.white.withOpacity(0.07) : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? accent : th.divider(dark)),
          boxShadow: active ? [] : [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 1)),
          ],
        ),
        child: Text(label, style: TextStyle(
          fontSize: 12,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          color: active ? Colors.white : th.textSec(dark),
        )),
      ),
    );
  }
}