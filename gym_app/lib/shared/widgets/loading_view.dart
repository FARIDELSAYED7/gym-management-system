import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class LoadingView extends StatefulWidget {
  final String message;
  const LoadingView({super.key, this.message = 'Loading...'});
  @override
  State<LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<LoadingView> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
  }
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final scale = 1.0 + _c.value * 0.08;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.scale(
                scale: scale,
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    gradient: AppColors.heroGradient,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.18 + _c.value * 0.18), blurRadius: 28, offset: const Offset(0, 12))],
                  ),
                  child: const Icon(Icons.bolt_rounded, color: AppColors.lime, size: 32),
                ),
              ),
              const SizedBox(height: 18),
              const SizedBox(width: 30, height: 3, child: LinearProgressIndicator(color: AppColors.lime, backgroundColor: AppColors.border)),
              const SizedBox(height: 12),
              Text(widget.message, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
            ],
          );
        },
      ),
    );
  }
}
