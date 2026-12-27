import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:trump/trump.dart';

import 'screens.dart';

const _orangeSeed = Color(0xFFFF9800);

void main() {
  runApp(const TrumpExampleApp());
}

class TrumpExampleApp extends StatefulWidget {
  const TrumpExampleApp({super.key});

  @override
  State<TrumpExampleApp> createState() => _TrumpExampleAppState();
}

class _TrumpExampleAppState extends State<TrumpExampleApp> {
  bool _isDarkMode = false;
  late final TrumpAddon _addon;

  @override
  void initState() {
    super.initState();
    _addon = TrumpAddon(
      triggerMode: TrumpTriggerMode.randomInterval,
      initialDelaySeconds: 5,
      showDurationSeconds: 30,
      minRandomIntervalSeconds: 10,
      maxRandomIntervalSeconds: 60,
    );
  }

  @override
  void dispose() {
    _addon.dispose();
    super.dispose();
  }

  ThemeData _theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _orangeSeed,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: brightness == Brightness.dark
          ? const Color(0xFF111318)
          : const Color(0xFFF7F5F1),
      appBarTheme: AppBarTheme(
        backgroundColor: brightness == Brightness.dark
            ? const Color(0xFF111318)
            : const Color(0xFFF7F5F1),
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EXAMPLE APP',
      debugShowCheckedModeBanner: false,
      supportedLocales: const [Locale('en'), Locale('pl')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      navigatorObservers: [_addon],
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: ExampleHomeScreen(
        isDarkMode: _isDarkMode,
        onThemeToggle: () => setState(() => _isDarkMode = !_isDarkMode),
      ),
    );
  }
}
