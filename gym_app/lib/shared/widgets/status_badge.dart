import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final IconData? icon;
  const StatusBadge(this.status, {super.key, this.icon});

  @override
  Widget build(BuildContext context) {
    final s = status.toLowerCase();
    Color bg; Color fg;
    switch (s) {
      case 'active':
      case 'paid':
      case 'booked':
        bg = AppColors.success.withValues(alpha: .12); fg = AppColors.success; break;
      case 'pending':
        bg = AppColors.warning.withValues(alpha: .15); fg = const Color(0xFFB07A12); break;
      case 'failed':
      case 'cancelled':
        bg = AppColors.error.withValues(alpha: .12); fg = AppColors.error; break;
      case 'expired':
      case 'inactive':
      default:
        bg = AppColors.border; fg = AppColors.textSecondary; break;
    }
    final label = status.isEmpty ? '' : status[0].toUpperCase() + status.substring(1).toLowerCase();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.14)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon ?? (s == 'active' || s == 'paid' || s == 'booked' ? Icons.check_circle_rounded : s == 'pending' ? Icons.schedule_rounded : s == 'failed' || s == 'cancelled' ? Icons.cancel_rounded : Icons.remove_circle_outline_rounded), size: 13, color: fg),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}
