import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'Core/theme/app_theme.dart';
import 'features/admin/screens/splash_screen.dart';

void main() {
  runApp(const BreworaApp());
}

class BreworaApp extends StatelessWidget {
  const BreworaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brewora Admin',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      scrollBehavior: const _NoScrollbarBehavior(),
      home: const SplashScreen(),
    );
  }
}

class _NoScrollbarBehavior extends MaterialScrollBehavior {
  const _NoScrollbarBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}
