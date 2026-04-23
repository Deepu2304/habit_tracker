import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme.dart';

class PrimaryBtn extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  const PrimaryBtn({super.key, required this.label, this.onTap});
  @override
  State<PrimaryBtn> createState() => _PrimaryBtnState();
}

class _PrimaryBtnState extends State<PrimaryBtn>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _s;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _s = Tween<double>(
      begin: 1,
      end: 0.97,
    ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = HabifyTheme().accent;
    return GestureDetector(
      onTapDown: (_) => _c.forward(),
      onTapUp: (_) {
        _c.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _c.reverse(),
      child: ScaleTransition(
        scale: _s,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: widget.onTap == null
                    ? Colors.grey.withOpacity(0.3)
                    : accent,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Center(
                child: Text(
                  widget.label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class OutlineBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const OutlineBtn({super.key, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: th.divider(dark)),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: th.textSec(dark),
            ),
          ),
        ),
      ),
    );
  }
}

class SocialBtn extends StatelessWidget {
  final String label, icon;
  final VoidCallback onTap;
  const SocialBtn({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: th.bg(dark),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: th.glassBorder(dark)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(icon, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: th.textPri(dark),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DangerBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const DangerBtn({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class InputField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label, hint;
  final IconData icon;
  final bool obs;
  final Widget? suffix;
  final TextInputType? type;
  const InputField({
    super.key,
    required this.ctrl,
    required this.label,
    required this.hint,
    required this.icon,
    this.obs = false,
    this.suffix,
    this.type,
  });

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: th.textSec(dark),
          ),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Container(
              decoration: BoxDecoration(
                color: th.bg(dark),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: th.glassBorder(dark)),
              ),
              child: TextField(
                controller: ctrl,
                obscureText: obs,
                keyboardType: type,
                style: TextStyle(fontSize: 15, color: th.textPri(dark)),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: TextStyle(color: th.textSec(dark), fontSize: 15),
                  prefixIcon: Icon(icon, color: th.textSec(dark), size: 20),
                  suffixIcon: suffix,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return Row(
      children: [
        Expanded(child: Divider(color: th.divider(dark))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'or',
            style: TextStyle(color: th.textSec(dark), fontSize: 13),
          ),
        ),
        Expanded(child: Divider(color: th.divider(dark))),
      ],
    );
  }
}
