import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/detail_scaffold.dart';
import '../../../../shared/widgets/feedback_state_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../data/schedule_repository.dart';

class GymHoursScreen extends StatefulWidget {
  const GymHoursScreen({super.key});
  @override
  State<GymHoursScreen> createState() => _GymHoursScreenState();
}

class _GymHoursScreenState extends State<GymHoursScreen> {
  late Future<List<GymScheduleRow>> _future;
  static const _days = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
  static const _short = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];

  @override
  void initState() {
    super.initState();
    _future = context.read<ScheduleRepository>().getSchedule();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Gym Hours',
      body: FutureBuilder<List<GymScheduleRow>>(
        future: _future,
        builder: (c, s) {
          if (s.connectionState != ConnectionState.done) return const LoadingView();
          if (s.hasError) {
            return FeedbackStateView(
              icon: Icons.error_outline,
              title: 'Could not load schedule',
              message: s.error.toString(),
              actionLabel: 'Retry',
              onAction: () => setState(() => _future = context.read<ScheduleRepository>().getSchedule()),
            );
          }
          final rows = s.data ?? [];
          if (rows.isEmpty) {
            return const FeedbackStateView(icon: Icons.schedule_outlined, title: 'Schedule not published', message: 'Gym hours have not been configured yet.');
          }
          final byDay = <int, GymScheduleRow>{};
          for (final r in rows) {
            byDay[r.dayOfWeek] = r;
          }
          final today = DateTime.now().weekday % 7;
          return RefreshIndicator(
            onRefresh: () async => setState(() => _future = context.read<ScheduleRepository>().getSchedule()),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: AppColors.heroGradient,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: .22), blurRadius: 26, offset: const Offset(0, 14))],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(999)),
                            child: const Text('OPENING HOURS', style: TextStyle(color: AppColors.lime, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
                          ),
                          const SizedBox(height: 12),
                          const Text('Plan your\ntraining time', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, height: 1.1, letterSpacing: -0.4)),
                          const SizedBox(height: 8),
                          Text('Today: ${byDay[today] == null ? 'Not set' : (byDay[today]!.isClosed ? 'Closed' : '${_fmt(byDay[today]!.opensAt)} - ${_fmt(byDay[today]!.closesAt)}')}',
                              style: const TextStyle(color: Color(0xFFC6D9CE), fontSize: 13, fontWeight: FontWeight.w600)),
                        ]),
                      ),
                      Container(width: 64, height: 64, decoration: BoxDecoration(color: AppColors.lime.withValues(alpha: .18), borderRadius: BorderRadius.circular(20)), child: const Icon(Icons.access_time_rounded, color: AppColors.lime, size: 30)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text('Weekly schedule', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                for (int d = 0; d < 7; d++) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: d == today ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: d == today ? AppColors.primary : AppColors.border),
                        boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: 0.05), blurRadius: 14, offset: const Offset(0, 6))],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(color: d == today ? AppColors.lime : AppColors.background, borderRadius: BorderRadius.circular(14)),
                            child: Center(child: Text(_short[d], style: TextStyle(color: d == today ? AppColors.primaryDark : AppColors.primary, fontWeight: FontWeight.w800, fontSize: 11))),
                          ),
                          const SizedBox(width: 14),
                          Expanded(child: Text(_days[d], style: TextStyle(color: d == today ? Colors.white : AppColors.text, fontWeight: FontWeight.w700))),
                          Text(
                            byDay[d] == null ? 'Not set' : (byDay[d]!.isClosed ? 'Closed' : '${_fmt(byDay[d]!.opensAt)} - ${_fmt(byDay[d]!.closesAt)}'),
                            style: TextStyle(
                              color: (byDay[d]?.isClosed ?? false) ? (d == today ? const Color(0xFFFFB3AE) : AppColors.error) : (d == today ? AppColors.lime : AppColors.textSecondary),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                if (context.canPop())
                  OutlinedButton.icon(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back_rounded), label: const Text('Go back'))
                else
                  OutlinedButton.icon(onPressed: () => context.go('/member/home'), icon: const Icon(Icons.home_rounded), label: const Text('Back to home')),
              ],
            ),
          );
        },
      ),
    );
  }

  String _fmt(String? t) {
    if (t == null) return '--';
    final parts = t.split(':');
    if (parts.length < 2) return t;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    final dt = DateTime(0, 1, 1, h, m);
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final am = dt.hour < 12 ? 'AM' : 'PM';
    return '$hour:${m.toString().padLeft(2, '0')} $am';
  }
}
