import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/password_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const PasswordMonsterApp());
}

class PasswordMonsterApp extends StatelessWidget {
  const PasswordMonsterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Password Monster',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const PasswordScreen(),
    );
  }
}
