import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme.dart';
import 'screens/splash.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
  ));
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
          seedColor: th.accent, brightness: Brightness.light),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: th.bg(true),
        colorScheme: ColorScheme.fromSeed(
          seedColor: th.accent, brightness: Brightness.dark),
      ),
      home: const SplashScreen(),
    );
  }
}