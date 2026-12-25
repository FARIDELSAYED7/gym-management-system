import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'ui_settings.dart';

/// Simple staggered fade+slide-in used across screens for a lively entrance.
class AnimatedReveal extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;
  const AnimatedReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 550),
    this.offset = const Offset(0, 24),
  });

  @override
  State<AnimatedReveal> createState() => _AnimatedRevealState();
}

class _AnimatedRevealState extends State<AnimatedReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _fade;
  late final Animation<double> _slide;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final enabled = Provider.of<UiSettings>(context, listen: false).animations;
    _c = AnimationController(vsync: this, duration: enabled ? widget.duration : Duration.zero);
    final curve = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    _fade = curve;
    _slide = curve;
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      _timer = Timer(widget.delay, () { if (mounted) _c.forward(); });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        return Opacity(
          opacity: _fade.value,
          child: Transform.translate(
            offset: Offset(widget.offset.dx * (1 - _slide.value), widget.offset.dy * (1 - _slide.value)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
