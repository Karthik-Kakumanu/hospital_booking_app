import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ThemedBackground extends StatelessWidget {
  final Widget child;
  const ThemedBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              color: Colors.teal,
              child: SvgPicture.asset(
                'assets/images/background_pattern.svg',
                fit: BoxFit.cover,
              )
                  .animate(
                onPlay: (controller) => controller.repeat(reverse: true),
              )
                  .scale(
                begin: const Offset(1.2, 1.2),
                end: const Offset(1.2, 1.2),
              )
                  .align(
                begin: const Alignment(-0.2, 0),
                end: const Alignment(0.2, 0),
                duration: 15.seconds,
              ),
            ),
          ),
          SafeArea(
            child: child,
          ),
        ],
      ),
    );
  }
}