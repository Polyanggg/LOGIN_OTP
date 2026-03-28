import 'package:flutter/material.dart';

/// Uppercase label with wide tracking — common in dashboards / dev tools.
class TechSectionLabel extends StatelessWidget {
  const TechSectionLabel(this.text, {super.key, this.icon, this.color});

  final String text;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = color ?? cs.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: c.withValues(alpha: 0.9)),
          const SizedBox(width: 6),
        ],
        Text(
          text.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            letterSpacing: 2.2,
            fontWeight: FontWeight.w600,
            color: c.withValues(alpha: 0.85),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// Pill badge with subtle border glow.
class TechBadge extends StatelessWidget {
  const TechBadge({
    super.key,
    required this.label,
    this.leading,
    this.dense = false,
  });

  final String label;
  final Widget? leading;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 10 : 12,
        vertical: dense ? 5 : 7,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: cs.primary.withValues(alpha: 0.12),
        border: Border.all(color: cs.primary.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: cs.primary.withValues(alpha: 0.12),
            blurRadius: 12,
            spreadRadius: 0,
          ),
        ],
      ),
      child: DefaultTextStyle.merge(
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: cs.primary,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 6)],
            Text(label),
          ],
        ),
      ),
    );
  }
}

/// Framed surface: glass-like panel with corner accents.
class TechGlassPanel extends StatelessWidget {
  const TechGlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                cs.surfaceContainerHighest.withValues(alpha: 0.55),
                cs.surface.withValues(alpha: 0.35),
              ],
            ),
            border: Border.all(color: cs.primary.withValues(alpha: 0.22)),
            boxShadow: [
              BoxShadow(
                color: cs.primary.withValues(alpha: 0.06),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Padding(padding: padding, child: child),
          ),
        ),
        Positioned(
          top: 8,
          left: 8,
          child: _CornerTick(color: cs.primary.withValues(alpha: 0.45)),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: Transform.rotate(
            angle: 1.5708,
            child: _CornerTick(color: cs.primary.withValues(alpha: 0.45)),
          ),
        ),
        Positioned(
          bottom: 8,
          left: 8,
          child: Transform.rotate(
            angle: -1.5708,
            child: _CornerTick(color: cs.primary.withValues(alpha: 0.45)),
          ),
        ),
        Positioned(
          bottom: 8,
          right: 8,
          child: Transform.rotate(
            angle: 3.14159,
            child: _CornerTick(color: cs.primary.withValues(alpha: 0.45)),
          ),
        ),
      ],
    );
  }
}

class _CornerTick extends StatelessWidget {
  const _CornerTick({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(14, 14),
      painter: _CornerPainter(color: color),
    );
  }
}

class _CornerPainter extends CustomPainter {
  _CornerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    const l = 10.0;
    canvas.drawLine(Offset.zero, const Offset(l, 0), p);
    canvas.drawLine(Offset.zero, Offset(0, l), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
