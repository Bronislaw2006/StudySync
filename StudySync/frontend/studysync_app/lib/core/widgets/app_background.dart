import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../theme/theme_controller.dart';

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
    final palette = theme.palette;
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
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colors.primary.withValues(alpha: 0.03),
                  Colors.transparent,
                  colors.accent.withValues(alpha: 0.06),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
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
        if (style == BackgroundStyle.aurora) ...[
          Positioned(
            top: -200,
            left: -200,
            child: _AuroraBlob(
              size: 500,
              opacity: 0.5,
              color1: palette.primary,
              color2: palette.accent,
            ),
          ),
          Positioned(
            top: 100,
            right: -250,
            child: _AuroraBlob(
              size: 600,
              opacity: 0.4,
              color1: palette.success,
              color2: palette.primary,
            ),
          ),
          Positioned(
            bottom: -200,
            left: 50,
            child: _AuroraBlob(
              size: 550,
              opacity: 0.45,
              color1: palette.warning,
              color2: palette.danger,
            ),
          ),
        ],
        if (style == BackgroundStyle.cyberpunk) ...[
          Positioned.fill(
            child: CustomPaint(
              painter: _CyberpunkPainter(
                primary: palette.primary,
                accent: palette.accent,
                background: colors.background,
              ),
            ),
          ),
        ],
        if (style == BackgroundStyle.neon3D) ...[
          Positioned(
            left: -1000,
            right: -1000,
            bottom: -500,
            height: 1200,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0025)
                ..rotateX(1.2),
              child: CustomPaint(
                painter: _NeonGridPainter(
                  lineColor: palette.primary.withValues(alpha: 0.8),
                  glowColor: palette.accent.withValues(alpha: 0.8),
                ),
              ),
            ),
          ),
        ],
        if (style == BackgroundStyle.matrix3D) ...[
          Positioned(
            left: -500,
            right: -500,
            top: -200,
            bottom: 0,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.002)
                ..rotateX(-0.8),
              child: CustomPaint(
                painter: _Matrix3DPainter(
                  color: palette.success.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        ],
        if (style == BackgroundStyle.liquid3D) ...[
          Positioned(
            top: -200,
            left: -150,
            child: _LiquidBlob(
              size: 500,
              color: palette.primary,
            ),
          ),
          Positioned(
            bottom: -150,
            right: -100,
            child: _LiquidBlob(
              size: 600,
              color: palette.accent,
            ),
          ),
          Positioned(
            top: 200,
            left: 100,
            child: _LiquidBlob(
              size: 400,
              color: palette.success.withValues(alpha: 0.6),
            ),
          ),
        ],
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _NoisePainter(
                color: colors.textSecondary.withValues(alpha: 0.03),
              ),
            ),
          ),
        ),
        Padding(
          padding: padding,
          child: child,
        ),
      ],
    );
  }

  LinearGradient? _baseGradient(BackgroundStyle style, AppThemeColors colors) {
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
      case BackgroundStyle.aurora:
        return LinearGradient(
          colors: [
            colors.background,
            colors.surface.withValues(alpha: 0.7),
            colors.background,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case BackgroundStyle.cyberpunk:
        return LinearGradient(
          colors: [
            colors.background,
            colors.background.withValues(alpha: 0.9),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case BackgroundStyle.neon3D:
        return LinearGradient(
          colors: [
            colors.surface.withValues(alpha: 0.8),
            colors.background,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case BackgroundStyle.matrix3D:
        return LinearGradient(
          colors: [
            Color(0xFF030A05),
            Color(0xFF0A1810),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case BackgroundStyle.liquid3D:
        return LinearGradient(
          colors: [
            colors.background,
            colors.surface.withValues(alpha: 0.7),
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

  const _Orb({required this.size, required this.opacity});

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
            colors: [palette.accent, palette.primary.withValues(alpha: 0.0)],
          ),
        ),
      ),
    );
  }
}

class _MeshBlob extends StatelessWidget {
  final double size;
  final double opacity;

  const _MeshBlob({required this.size, required this.opacity});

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
            colors: [palette.primary, palette.accent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }
}

class _AuroraBlob extends StatelessWidget {
  final double size;
  final double opacity;
  final Color color1;
  final Color color2;

  const _AuroraBlob({
    required this.size,
    required this.opacity,
    required this.color1,
    required this.color2,
  });

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
      child: Opacity(
        opacity: opacity,
        child: Container(
          height: size,
          width: size * 1.5,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size),
            gradient: LinearGradient(colors: [color1, color2]),
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final Color lineColor;
  final Color glowColor;

  _GridPainter({required this.lineColor, required this.glowColor});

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
        colors: [glowColor, Colors.transparent],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.75, size.height * 0.2),
          radius: size.shortestSide * 0.6,
        ),
      );

    canvas.drawRect(Offset.zero & size, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor || oldDelegate.glowColor != glowColor;
}

class _NeonGridPainter extends CustomPainter {
  final Color lineColor;
  final Color glowColor;

  _NeonGridPainter({required this.lineColor, required this.glowColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor.withValues(alpha: 0.5)
      ..strokeWidth = 2.0;

    final glowPaint = Paint()
      ..color = glowColor.withValues(alpha: 0.15)
      ..strokeWidth = 8.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    const step = 80.0;
    
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), glowPaint);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    
    // Draw horizontal lines with increasing spacing to enhance 3D effect in perspective
    double y = 0;
    double currentStep = 20.0;
    while(y <= size.height) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), glowPaint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      y += currentStep;
      currentStep *= 1.1; 
    }
  }

  @override
  bool shouldRepaint(covariant _NeonGridPainter oldDelegate) => true;
}

class _CyberpunkPainter extends CustomPainter {
  final Color primary;
  final Color accent;
  final Color background;

  _CyberpunkPainter({
    required this.primary,
    required this.accent,
    required this.background,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    final path1 = Path()
      ..moveTo(0, size.height * 0.3)
      ..lineTo(size.width * 0.4, 0)
      ..lineTo(0, 0)
      ..close();
    paint.color = primary.withValues(alpha: 0.1);
    canvas.drawPath(path1, paint);

    final path2 = Path()
      ..moveTo(size.width, size.height * 0.7)
      ..lineTo(size.width * 0.6, size.height)
      ..lineTo(size.width, size.height)
      ..close();
    paint.color = accent.withValues(alpha: 0.1);
    canvas.drawPath(path2, paint);
    
    // Draw diagonal tech lines
    final linePaint = Paint()
      ..color = primary.withValues(alpha: 0.2)
      ..strokeWidth = 2.0;
      
    final glowLinePaint = Paint()
      ..color = accent.withValues(alpha: 0.4)
      ..strokeWidth = 1.0;
      
    for (double i = -size.height; i < size.width; i += 120) {
      canvas.drawLine(Offset(i, 0), Offset(i + size.height * 0.8, size.height * 0.8), linePaint);
      canvas.drawLine(Offset(i + 4, 0), Offset(i + 4 + size.height * 0.8, size.height * 0.8), glowLinePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CyberpunkPainter oldDelegate) => true;
}

class _NoisePainter extends CustomPainter {
  final Color color;

  const _NoisePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const spacing = 28.0;
    const radius = 1.2;

    for (double y = 0; y <= size.height; y += spacing) {
      final shift = ((y / spacing).floor().isEven ? 10.0 : 0.0);
      for (double x = shift; x <= size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NoisePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _Matrix3DPainter extends CustomPainter {
  final Color color;

  _Matrix3DPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..strokeWidth = 4.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    const stepX = 60.0;
    const stepY = 120.0;
    
    // Draw vertical drops
    for (double x = 0; x <= size.width; x += stepX) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), glowPaint);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    
    // Draw horizontal connections
    for (double y = 0; y <= size.height; y += stepY) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 40), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _Matrix3DPainter oldDelegate) => true;
}

class _LiquidBlob extends StatelessWidget {
  final double size;
  final Color color;

  const _LiquidBlob({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
      child: Transform.rotate(
        angle: 0.5,
        child: Container(
          height: size,
          width: size * 1.2,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(size * 0.4),
              topRight: Radius.circular(size * 0.7),
              bottomLeft: Radius.circular(size * 0.6),
              bottomRight: Radius.circular(size * 0.3),
            ),
            gradient: RadialGradient(
              colors: [color.withValues(alpha: 0.8), color.withValues(alpha: 0.2)],
            ),
          ),
        ),
      ),
    );
  }
}
