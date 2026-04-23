import 'package:flutter/material.dart';
import 'theme.dart';

PageRoute fadeRoute(Widget page) => PageRouteBuilder(
  pageBuilder: (_, __, ___) => page,
  transitionsBuilder: (_, anim, __, child) => FadeTransition(
    opacity: CurvedAnimation(parent: anim, curve: Curves.easeInOut),
    child: child,
  ),
  transitionDuration: const Duration(milliseconds: 500),
);

PageRoute slideUpRoute(Widget page) => PageRouteBuilder(
  pageBuilder: (_, __, ___) => page,
  transitionsBuilder: (_, anim, __, child) => SlideTransition(
    position: Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
    child: child,
  ),
  transitionDuration: const Duration(milliseconds: 400),
);

PageRoute slideRightRoute(Widget page) => PageRouteBuilder(
  pageBuilder: (_, __, ___) => page,
  transitionsBuilder: (_, anim, __, child) => SlideTransition(
    position: Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
    child: child,
  ),
  transitionDuration: const Duration(milliseconds: 300),
);

AppBar habifyAppBar(BuildContext ctx, String title) {
  final dark = HabifyTheme().isDarkContext(ctx);
  final th = HabifyTheme();
  return AppBar(
    backgroundColor: th.bg(dark),
    elevation: 0,
    centerTitle: true,
    title: Text(
      title,
      style: TextStyle(
        color: th.textPri(dark),
        fontWeight: FontWeight.w700,
        fontSize: 17,
      ),
    ),
    leading: GestureDetector(
      onTap: () {
        SoundEngine().nav();
        Navigator.pop(ctx);
      },
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: th.surface(dark).withOpacity(0.8),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: th.glassBorder(dark)),
        ),
        child: Icon(
          Icons.arrow_back_ios_new_rounded,
          color: th.textSec(dark),
          size: 16,
        ),
      ),
    ),
  );
}
