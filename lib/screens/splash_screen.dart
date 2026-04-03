import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bwallpaper/constants/app_theme.dart';
import 'package:bwallpaper/screens/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 3200), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 700),
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(fit: StackFit.expand, children: [
        // Background radial glows
        Positioned(
          top: -120, right: -120,
          child: _glow(400, AppColors.primary.withOpacity(0.12)),
        ),
        Positioned(
          bottom: -160, left: -100,
          child: _glow(500, AppColors.secondary.withOpacity(0.08)),
        ),
        // Centre content
        Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          // Ball icon with glow
          Container(
            width: 130, height: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF00FF87), Color(0xFF00C853)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.55),
                  blurRadius: 50, spreadRadius: 10,
                ),
              ],
            ),
            child: const Icon(Icons.sports_soccer, color: Colors.black, size: 72),
          )
              .animate()
              .scale(duration: 900.ms, curve: Curves.elasticOut)
              .then()
              .shimmer(duration: 1300.ms, color: AppColors.secondary.withOpacity(0.7)),

          const SizedBox(height: 36),

          // App name
          Text('BWALLPAPER',
            style: GoogleFonts.rajdhani(
              fontSize: 50, fontWeight: FontWeight.w900,
              color: Colors.white, letterSpacing: 7,
            ),
          ).animate().fadeIn(delay: 400.ms, duration: 600.ms).slideY(begin: 0.3),

          const SizedBox(height: 10),

          Text('AI FOOTBALL WALLPAPERS',
            style: GoogleFonts.inter(
              fontSize: 13, color: AppColors.primary,
              fontWeight: FontWeight.w600, letterSpacing: 3,
            ),
          ).animate().fadeIn(delay: 700.ms, duration: 600.ms),

          const SizedBox(height: 90),

          // Progress bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                minHeight: 3,
                backgroundColor: AppColors.border,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
          ).animate().fadeIn(delay: 1000.ms, duration: 400.ms),

          const SizedBox(height: 18),

          Text('Powered by AI',
            style: GoogleFonts.inter(
              fontSize: 12, color: AppColors.textSecondary, letterSpacing: 1,
            ),
          ).animate().fadeIn(delay: 1200.ms, duration: 400.ms),
        ]),
      ]),
    );
  }

  Widget _glow(double size, Color color) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, Colors.transparent]),
    ),
  );
}
