import 'package:flutter/material.dart';

import 'screens/main_screen.dart';

void main() {
  runApp(const ChromePlateApp());
}

class ChromePlateApp extends StatelessWidget {
  const ChromePlateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Chrome Plate',
      debugShowCheckedModeBanner: false,
      home: MainScreen(),
    );
  }
}
