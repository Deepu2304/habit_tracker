import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme.dart';
import 'storage.dart';
import 'screens/splash.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  await HabifyStorage().init();

  HabifyTheme().onThemeChanged = (accent, mode) {
    HabifyStorage().saveTheme(accentColor: accent.value, mode: mode);
  };
  HabifyTheme().onUserChanged = (name, email) {
    HabifyStorage().saveUser(name, email);
  };

  final storage = HabifyStorage();
  if (storage.savedAccent != null) {
    HabifyTheme().setAccent(Color(storage.savedAccent!));
  }
  if (storage.savedMode != null) {
    const map = {
      'light': AppThemeMode.light,
      'dark': AppThemeMode.dark,
      'auto': AppThemeMode.auto,
    };
    final m = map[storage.savedMode];
    if (m != null) HabifyTheme().setThemeMode(m);
  }
  if (storage.userName.isNotEmpty) {
    HabifyTheme().setUser(storage.userName, storage.userEmail);
  }

  runApp(const HabifyApp());
}

class HabifyApp extends StatefulWidget {
  const HabifyApp({super.key});
  @override
  State<HabifyApp> createState() => _HabifyAppState();
}

class _HabifyAppState extends State<HabifyApp> {
  @override
  void initState() {
    super.initState();
    HabifyTheme().addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final th = HabifyTheme();
    return MaterialApp(
      title: 'Habify',
      debugShowCheckedModeBanner: false,
      themeMode: th.materialThemeMode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: th.bg(false),
        colorScheme: ColorScheme.fromSeed(
          seedColor: th.accent,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: th.bg(true),
        colorScheme: ColorScheme.fromSeed(
          seedColor: th.accent,
          brightness: Brightness.dark,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
