import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

/// Arcade-style backdrop: deep space gradient, stars, subtle scanlines.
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
              begin: Alignment.topCenter,
              end: bottomHeavy ? Alignment.bottomCenter : Alignment.bottomRight,
              colors: [
                Color.lerp(colorScheme.surface, const Color(0xFF2D1B4E), 0.35)!,
                colorScheme.surface,
                Color.lerp(
                  colorScheme.surface,
                  colorScheme.tertiary.withValues(alpha: 0.15),
                  0.5,
                )!,
              ],
              stops: const [0.0, 0.45, 1.0],
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _StarfieldPainter(
                seed: 7,
                starColor: colorScheme.onInverseSurface.withValues(alpha: 0.55),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _ScanlinePainter(
                lineColor: Colors.black.withValues(alpha: 0.12),
              ),
            ),
          ),
        ),
        Positioned(
          top: -80,
          right: -20,
          child: _GlowBlob(
            diameter: 220,
            color: colorScheme.primary.withValues(alpha: 0.12),
          ),
        ),
        Positioned(
          bottom: -100,
          left: -40,
          child: _GlowBlob(
            diameter: 280,
            color: colorScheme.secondary.withValues(alpha: 0.1),
          ),
        ),
        Positioned(
          top: size.height * 0.25,
          left: -50,
          child: _GlowBlob(
            diameter: 140,
            color: colorScheme.tertiary.withValues(alpha: 0.08),
          ),
        ),
        child,
      ],
    );
  }
}

class _StarfieldPainter extends CustomPainter {
  _StarfieldPainter({required this.seed, required this.starColor});

  final int seed;
  final Color starColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    final paint = Paint()..color = starColor;
    for (var i = 0; i < 120; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height;
      final r = rnd.nextDouble() * 1.4 + 0.4;
      paint.color = starColor.withValues(
        alpha: rnd.nextDouble() * 0.5 + 0.2,
      );
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarfieldPainter oldDelegate) {
    return oldDelegate.starColor != starColor;
  }
}

class _ScanlinePainter extends CustomPainter {
  _ScanlinePainter({required this.lineColor});

  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = lineColor;
    for (double y = 0; y < size.height; y += 3) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScanlinePainter oldDelegate) => false;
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
