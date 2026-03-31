import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/theme_controller.dart';
import '../theme/app_theme.dart';

class AppBackground extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const AppBackground({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    final colors = theme.colors;
    final style = theme.backgroundStyle;

    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              color: colors.background,
              gradient: _baseGradient(style, colors),
            ),
          ),
        ),
        if (style == BackgroundStyle.softGradient) ...[
          const Positioned(
            top: -120,
            right: -80,
            child: _Orb(size: 260, opacity: 0.35),
          ),
          const Positioned(
            bottom: -140,
            left: -60,
            child: _Orb(size: 300, opacity: 0.28),
          ),
        ],
        if (style == BackgroundStyle.gridGlow)
          Positioned.fill(
            child: CustomPaint(
              painter: _GridPainter(
                lineColor: colors.textSecondary.withValues(alpha: 0.18),
                glowColor: colors.accent.withValues(alpha: 0.18),
              ),
            ),
          ),
        if (style == BackgroundStyle.mesh) ...[
          const Positioned(
            top: -80,
            left: -60,
            child: _MeshBlob(size: 220, opacity: 0.25),
          ),
          const Positioned(
            top: 120,
            right: -90,
            child: _MeshBlob(size: 260, opacity: 0.22),
          ),
          const Positioned(
            bottom: -120,
            right: 40,
            child: _MeshBlob(size: 240, opacity: 0.2),
          ),
        ],
        Padding(
          padding: padding,
          child: child,
        ),
      ],
    );
  }

  LinearGradient? _baseGradient(
    BackgroundStyle style,
    AppThemeColors colors,
  ) {
    switch (style) {
      case BackgroundStyle.softGradient:
        return LinearGradient(
          colors: [
            colors.background,
            colors.primary.withValues(alpha: 0.06),
            colors.accent.withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case BackgroundStyle.gridGlow:
        return LinearGradient(
          colors: [
            colors.background,
            colors.surface.withValues(alpha: 0.9),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case BackgroundStyle.mesh:
        return LinearGradient(
          colors: [
            colors.background,
            colors.surface.withValues(alpha: 0.92),
            colors.background,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case BackgroundStyle.solid:
        return null;
    }
  }
}

class _Orb extends StatelessWidget {
  final double size;
  final double opacity;

  const _Orb({
    required this.size,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.read<ThemeController>().palette;
    return Opacity(
      opacity: opacity,
      child: Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              palette.accent,
              palette.primary.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}

class _MeshBlob extends StatelessWidget {
  final double size;
  final double opacity;

  const _MeshBlob({
    required this.size,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.read<ThemeController>().palette;
    return Opacity(
      opacity: opacity,
      child: Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size / 2),
          gradient: LinearGradient(
            colors: [
              palette.primary,
              palette.accent,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final Color lineColor;
  final Color glowColor;

  _GridPainter({
    required this.lineColor,
    required this.glowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 0.6;

    const step = 48.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          glowColor,
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.75, size.height * 0.2),
          radius: size.shortestSide * 0.6,
        ),
      );

    canvas.drawRect(Offset.zero & size, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.glowColor != glowColor;
  }
}
