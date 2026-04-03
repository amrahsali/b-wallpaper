import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bwallpaper/constants/app_theme.dart';
import 'package:bwallpaper/screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const BWallpaperApp());
}

class BWallpaperApp extends StatelessWidget {
  const BWallpaperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BWallpaper – AI Football Wallpapers',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const SplashScreen(),
    );
  }
}
