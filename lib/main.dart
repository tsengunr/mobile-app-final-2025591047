import 'package:flutter/material.dart';

import 'screens/main_screen.dart';

void main() {
  runApp(const ChromePlateApp());
}

class ChromePlateApp extends StatelessWidget {
  const ChromePlateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chrome Plate',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF68727D)),
      ),
      home: const MainScreen(),
    );
  }
}
