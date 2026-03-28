import 'dart:ui';

import 'package:flutter/material.dart';

/// Tech-style backdrop: gradient mesh, subtle grid, soft glow orbs.
class AuthBackground extends StatelessWidget {
  const AuthBackground({
    super.key,
    required this.child,
    this.bottomHeavy = false,
  });

  final Widget child;
  final bool bottomHeavy;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: bottomHeavy ? Alignment.bottomCenter : Alignment.bottomRight,
              colors: [
                colorScheme.surface,
                Color.lerp(
                  colorScheme.surface,
                  colorScheme.primary.withValues(alpha: 0.35),
                  0.25,
                )!,
                colorScheme.surfaceContainerLow.withValues(alpha: 0.85),
              ],
              stops: const [0.0, 0.42, 1.0],
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _TechGridPainter(
                lineColor: colorScheme.primary.withValues(alpha: 0.07),
                step: 28,
              ),
            ),
          ),
        ),
        Positioned(
          top: -100,
          right: -40,
          child: _GlowBlob(
            diameter: 260,
            color: colorScheme.primary.withValues(alpha: 0.18),
          ),
        ),
        Positioned(
          bottom: -60,
          left: -70,
          child: _GlowBlob(
            diameter: 220,
            color: colorScheme.tertiary.withValues(alpha: 0.14),
          ),
        ),
        Positioned(
          top: size.height * 0.32,
          left: -20,
          child: _GlowBlob(
            diameter: 140,
            color: colorScheme.secondary.withValues(alpha: 0.1),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.35),
                  radius: 0.95,
                  colors: [
                    colorScheme.primary.withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _TechGridPainter extends CustomPainter {
  _TechGridPainter({required this.lineColor, required this.step});

  final Color lineColor;
  final double step;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 0.5;

    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TechGridPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor || oldDelegate.step != step;
  }
}

class _GlowBlob extends StatelessWidget {
  const _GlowBlob({required this.diameter, required this.color});

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 48, sigmaY: 48),
        child: Container(
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
      ),
    );
  }
}
