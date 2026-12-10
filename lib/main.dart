import 'package:flutter/material.dart';

import 'data.dart';
import 'screens/about.dart';
import 'screens/analyzing.dart';
import 'screens/history.dart';
import 'screens/home.dart';
import 'screens/result.dart';
import 'screens/scan.dart';
import 'screens/treatment.dart';
import 'theme.dart';

void main() => runApp(const MoldSApp());

class MoldSApp extends StatelessWidget {
  const MoldSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MOLD-S',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: _screenFor(Uri.base.queryParameters['screen']),
      builder: (context, child) {
        final width = MediaQuery.sizeOf(context).width;
        if (width <= 560) return child ?? const SizedBox.shrink();
        return ColoredBox(
          color: const Color(0xFFE7E2D6),
          child: Center(
            child: Container(
              width: 430,
              decoration: const BoxDecoration(
                border: Border.symmetric(
                  vertical: BorderSide(color: C.line),
                ),
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }

  Widget _screenFor(String? screen) {
    return switch (screen) {
      'scan' => const ScanScreen(),
      'analyzing' => const AnalyzingScreen(standalone: true),
      'result' => ResultScreen(result: demoMain, standalone: true),
      'treatment' => const TreatmentScreen(standalone: true),
      'history' => const HistoryScreen(standalone: true),
      'about' => const AboutScreen(standalone: true),
      _ => const HomeScreen(),
    };
  }
}
