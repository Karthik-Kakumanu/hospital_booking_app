// lib/screens/hospital_splash_screen.dart (FULLY CORRECTED)

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';

import 'initialization_screen.dart';

class HospitalSplashScreen extends StatefulWidget {
  const HospitalSplashScreen({super.key});

  @override
  State<HospitalSplashScreen> createState() => _HospitalSplashScreenState();
}

class _HospitalSplashScreenState extends State<HospitalSplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    // I've shortened the delay slightly for faster testing, you can change it back.
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const InitializationScreen(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    }
  }

  final Color _deepSpaceBlue = const Color(0xFF0D1B2A);
  final Color _accentMint = const Color(0xFF1DE9B6);
  final Color _starWhite = Colors.white;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: _deepSpaceBlue,
      body: Stack(
        children: [
          const StardustBackground(),
          // <<<--- FIX: Wrap the main content in a SingleChildScrollView ---
          // This ensures that if the content is too tall for the screen,
          // it becomes scrollable instead of causing an overflow error.
          // For a splash screen, it's often better to just prevent the overflow.
          // A better fix is to ensure the layout itself is flexible.
          // Let's use a more robust layout structure.
          Center(
            // Using Center ensures the content stays in the middle.
            // Wrapping the inner Column with SingleChildScrollView is the key.
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(), // Optional: for a nice scroll effect if needed
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  // Ensures the content column doesn't try to be taller than the screen.
                  minHeight: MediaQuery.of(context).size.height,
                ),
                child: IntrinsicHeight( // Ensures the Column tries to be as compact as possible.
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Spacer(flex: 2), // Adjusted flex factor
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: screenWidth * 0.7, // Slightly smaller for more padding
                            height: screenWidth * 0.7,
                            child: Lottie.asset(
                              'assets/lottie/heart_pulse.json',
                            ),
                          )
                              .animate()
                              .fadeIn(duration: 800.ms, delay: 500.ms)
                              .scale(
                            begin: const Offset(0.5, 0.5),
                            end: const Offset(1, 1),
                            duration: 800.ms,
                            delay: 500.ms,
                            curve: Curves.easeOutBack,
                          ),
                          ColorFiltered(
                            colorFilter: ColorFilter.mode(
                              _deepSpaceBlue,
                              BlendMode.srcIn,
                            ),
                            child: SizedBox(
                              width: screenWidth * 0.7,
                              height: screenWidth * 0.7,
                              child: Lottie.asset(
                                'assets/lottie/heart_pulse.json',
                              ),
                            ),
                          ).animate().fadeIn(
                            delay: 1200.ms,
                            duration: 600.ms,
                          ),
                          Icon(
                            Icons.add_circle_outline_rounded,
                            size: 80.0,
                            color: _accentMint,
                          )
                              .animate()
                              .fadeIn(duration: 600.ms, delay: 1200.ms)
                              .scale(
                            begin: const Offset(0.5, 0.5),
                            end: const Offset(1, 1),
                            duration: 600.ms,
                            delay: 1200.ms,
                            curve: Curves.elasticOut,
                          )
                              .shimmer(
                            delay: 1400.ms,
                            duration: 1500.ms,
                            color: _starWhite,
                            angle: 45,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "BookMyOPCard",
                        style: GoogleFonts.poppins(
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: _starWhite,
                          letterSpacing: 1.2,
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 800.ms, delay: 1500.ms)
                          .slideY(
                          begin: 0.5,
                          duration: 800.ms,
                          curve: Curves.easeOutCirc),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          "Opening the door to better health...",
                          textAlign: TextAlign.center, // Added for better wrapping on small screens
                          style: GoogleFonts.poppins(
                            color: _starWhite.withAlpha(178),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 800.ms, delay: 2500.ms),
                      ),
                      const Spacer(flex: 3), // Adjusted flex factor
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// The StardustBackground code is fine and does not need changes.
class StardustBackground extends StatefulWidget {
  const StardustBackground({super.key});

  @override
  State<StardustBackground> createState() => _StardustBackgroundState();
}

class _StardustBackgroundState extends State<StardustBackground> {
  final List<Particle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _generateParticles();
      }
    });
  }

  void _generateParticles() {
    final size = MediaQuery.of(context).size;
    for (int i = 0; i < 40; i++) {
      _particles.add(
        Particle(
          _random.nextDouble() * size.width,
          _random.nextDouble() * size.height,
          _random.nextDouble() * 2.5 + 0.5,
          Colors.white.withOpacity(_random.nextDouble() * 0.3 + 0.05),
          Duration(seconds: _random.nextInt(20) + 15),
          Offset(_random.nextDouble() * 40 - 20, _random.nextDouble() * 40 - 20),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: _particles.map((p) {
        return Positioned(
          top: p.y,
          left: p.x,
          child: Container(
            width: p.size,
            height: p.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.color,
              boxShadow: [
                BoxShadow(
                  color: p.color.withOpacity(0.5),
                  blurRadius: p.size * 2,
                )
              ],
            ),
          )
              .animate(
            onPlay: (controller) => controller.repeat(reverse: true),
          )
              .move(
            duration: p.duration,
            begin: Offset.zero,
            end: p.drift,
          ),
        );
      }).toList(),
    ).animate().fadeIn(duration: 800.ms, delay: 100.ms);
  }
}

class Particle {
  final double x;
  final double y;
  final double size;
  final Color color;
  final Duration duration;
  final Offset drift;
  Particle(this.x, this.y, this.size, this.color, this.duration, this.drift);
}