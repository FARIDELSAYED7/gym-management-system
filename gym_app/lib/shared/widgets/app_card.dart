import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? color;
  final bool showShadow;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.gradient,
    this.color,
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? AppColors.surface) : null,
        gradient: gradient ?? (color == null ? AppColors.cardSheen : null),
        borderRadius: radius,
        border: Border.all(color: gradient != null ? Colors.white.withValues(alpha: 0.25) : AppColors.border),
        boxShadow: showShadow
            ? [
                BoxShadow(color: AppColors.primaryDark.withValues(alpha: 0.06), blurRadius: 24, offset: const Offset(0, 10)),
                BoxShadow(color: Colors.white.withValues(alpha: 0.9), blurRadius: 0, offset: const Offset(0, -1)),
              ]
            : const [],
      ),
      child: child,
    );
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, borderRadius: radius, child: card),
    );
  }
}
