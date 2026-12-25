import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'package:provider/provider.dart';
import 'ui_settings.dart';

/// Atmospheric background with soft blobs and a subtle grid, giving the app
/// a modern 3D / depth feel without heavy assets.
class SceneBackground extends StatelessWidget {
  final Widget child;
  final bool dark;
  final bool showGrid;
  const SceneBackground({super.key, required this.child, this.dark = false, this.showGrid = true});

  @override
  Widget build(BuildContext context) {
    final ambient = context.watch<UiSettings>().ambientEffects;
    final base = dark ? AppColors.primaryDark : AppColors.background;
    return ColoredBox(
      color: base,
      child: Stack(
        children: [
          if (ambient && dark) ...[
            const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: AppColors.heroGradient))),
            Positioned(top: -120, right: -80, child: _GlowBlob(size: 320, colors: [AppColors.lime.withValues(alpha: .35), Colors.transparent])),
            Positioned(bottom: 120, left: -100, child: _GlowBlob(size: 280, colors: [const Color(0xFF5ED6A2).withValues(alpha: .25), Colors.transparent])),
            Positioned(top: 220, left: -40, child: _Ring(size: 180, color: Colors.white.withValues(alpha: .06))),
            Positioned(bottom: -30, right: -20, child: _Ring(size: 220, color: AppColors.lime.withValues(alpha: .12))),
          ] else if (ambient) ...[
            Positioned(top: -140, right: -100, child: _GlowBlob(size: 340, colors: [AppColors.lime.withValues(alpha: .35), Colors.transparent])),
            Positioned(top: 260, left: -120, child: _GlowBlob(size: 300, colors: [const Color(0xFF8FD9B6).withValues(alpha: .25), Colors.transparent])),
            Positioned(bottom: -120, right: -60, child: _GlowBlob(size: 320, colors: [AppColors.primary.withValues(alpha: .10), Colors.transparent])),
            if (showGrid)
              Positioned.fill(
                child: Opacity(
                  opacity: 0.35,
                  child: CustomPaint(painter: _GridPainter()),
                ),
              ),
          ],
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _GlowBlob extends StatelessWidget {
  final double size;
  final List<Color> colors;
  const _GlowBlob({required this.size, required this.colors});
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: colors),
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  final double size;
  final Color color;
  const _Ring({required this.size, required this.color});
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.rotate(
        angle: -math.pi / 10,
        child: Container(
          width: size,
          height: size * 0.62,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size),
            border: Border.all(color: color, width: 1.4),
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFB9CFC1).withValues(alpha: 0.25)
      ..strokeWidth = 1;
    const gap = 36.0;
    for (double x = 0; x < size.width; x += gap) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += gap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
