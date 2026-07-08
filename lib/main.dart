// main.dart

import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'core/theme/app_colors.dart';
import 'features/auth/presentation/views/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  const windowOptions = WindowOptions(
    minimumSize: Size(800, 600),
    size: Size(1100, 650),
    center: true,
  );
  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(const AbhatiApp());
}

class AbhatiApp extends StatelessWidget {
  const AbhatiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Abhati Project',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryOrange),
        useMaterial3: true,
        splashFactory: NoSplash.splashFactory,
        hoverColor: Colors.transparent,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        focusColor: Colors.transparent,
        checkboxTheme: const CheckboxThemeData(
          overlayColor: WidgetStatePropertyAll(Colors.transparent),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(overlayColor: Colors.transparent),
        ),
        scrollbarTheme: ScrollbarThemeData(
          thumbVisibility: const WidgetStatePropertyAll(false),
        ),
      ),
      home: const LoginPage(),
    );
  }
}