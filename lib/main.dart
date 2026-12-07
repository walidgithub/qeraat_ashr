import 'package:flutter/material.dart';
import 'repositories/qiraat_repository.dart';
import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const QiraatAshrApp());
}

class QiraatAshrApp extends StatefulWidget {
  final QiraatRepository repository;

  const QiraatAshrApp({
    super.key,
    this.repository = const MockQiraatRepository(),
  });

  @override
  State<QiraatAshrApp> createState() => _QiraatAshrAppState();
}

class _QiraatAshrAppState extends State<QiraatAshrApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'القراءات العشر بالهامش',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: HomeShell(
        repository: widget.repository,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
