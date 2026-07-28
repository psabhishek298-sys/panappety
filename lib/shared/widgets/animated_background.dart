import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class AnimatedBackground extends StatelessWidget {
  final Widget child;

  const AnimatedBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base Background
        Container(color: AppColors.background),
        
        // Animated Glow 1
        Positioned(
          top: -100,
          right: -50,
          child: _GlowSphere(
            color: AppColors.neonBlue.withOpacity(0.08),
            size: 400,
          ),
        ),
        
        // Animated Glow 2
        Positioned(
          bottom: -100,
          left: -50,
          child: _GlowSphere(
            color: AppColors.neonPurple.withOpacity(0.08),
            size: 400,
          ),
        ),

        // Subtle Pattern Overlay (Optional)
        Opacity(
          opacity: 0.02,
          child: Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage('https://www.transparenttextures.com/patterns/carbon-fibre.png'),
                repeat: ImageRepeat.repeat,
              ),
            ),
          ),
        ),

        child,
      ],
    );
  }
}

class _GlowSphere extends StatelessWidget {
  final Color color;
  final double size;

  const _GlowSphere({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: 100,
            spreadRadius: 50,
          ),
        ],
      ),
    );
  }
}
