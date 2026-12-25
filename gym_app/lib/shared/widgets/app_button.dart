import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum AppButtonVariant { primary, secondary, danger, lime, ghost }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final AppButtonVariant variant;
  final IconData? icon;
  const AppButton({super.key, required this.label, this.onPressed, this.loading=false, this.variant=AppButtonVariant.primary, this.icon});

  @override
  Widget build(BuildContext context) {
    final fg = switch (variant) {
      AppButtonVariant.primary => Colors.white,
      AppButtonVariant.secondary => AppColors.primary,
      AppButtonVariant.danger => Colors.white,
      AppButtonVariant.lime => AppColors.primaryDark,
      AppButtonVariant.ghost => Colors.white,
    };
    final child = loading
        ? SizedBox(width:20,height:20,child:CircularProgressIndicator(strokeWidth:2.2,color:fg))
        : Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children:[
            if (icon!=null) ...[Icon(icon, size:18), const SizedBox(width:8)],
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
          ]);

    final style = switch (variant) {
      AppButtonVariant.primary => ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      AppButtonVariant.secondary => OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.border, width: 1.2),
          backgroundColor: Colors.white,
        ),
      AppButtonVariant.danger => ElevatedButton.styleFrom(
          backgroundColor: AppColors.error,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      AppButtonVariant.lime => ElevatedButton.styleFrom(
          backgroundColor: AppColors.lime,
          foregroundColor: AppColors.primaryDark,
          elevation: 0,
        ),
      AppButtonVariant.ghost => OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.35), width: 1.2),
          backgroundColor: Colors.white.withValues(alpha: 0.06),
        ),
    };

    final button = switch (variant) {
      AppButtonVariant.secondary || AppButtonVariant.ghost => OutlinedButton(onPressed: loading?null:onPressed, style: style, child: child),
      _ => ElevatedButton(onPressed: loading?null:onPressed, style: style, child: child),
    };

    // Subtle glow for primary/lime
    final glowColor = switch (variant) {
      AppButtonVariant.primary => AppColors.primary.withValues(alpha: 0.28),
      AppButtonVariant.lime => AppColors.lime.withValues(alpha: 0.35),
      AppButtonVariant.danger => AppColors.error.withValues(alpha: 0.22),
      _ => Colors.transparent,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: glowColor == Colors.transparent ? const [] : [
          BoxShadow(color: glowColor, blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: button,
    );
  }
}
