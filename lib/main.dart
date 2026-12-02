import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Yk55App());
}

class Yk55App extends StatelessWidget {
  const Yk55App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LC355-A 55주년 기념지',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}
