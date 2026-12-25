import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/decor/animated_reveal.dart';
import '../../../../shared/widgets/decor/scene_background.dart';
import '../../../../shared/widgets/feedback_state_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../data/booking_repository.dart';

class MySessionsScreen extends StatefulWidget {
  const MySessionsScreen({super.key});
  @override
  State<MySessionsScreen> createState() => _MySessionsScreenState();
}

class _MySessionsScreenState extends State<MySessionsScreen> with SingleTickerProviderStateMixin {
  late Future<List<SessionBooking>> _future;
  late TabController _tab;
  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _future = context.read<BookingRepository>().getMyMemberSessions();
  }
  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _future = context.read<BookingRepository>().getMyMemberSessions());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      title: 'My Sessions',
      currentRoute: '/member/sessions',
      items: const [
        NavItem('Home', Icons.home_rounded, '/member/home'),
        NavItem('Plans', Icons.card_membership_rounded, '/member/plans'),
        NavItem('Trainers', Icons.fitness_center_rounded, '/member/trainers'),
        NavItem('Sessions', Icons.calendar_month_rounded, '/member/sessions'),
        NavItem('Profile', Icons.person_rounded, '/member/profile'),
      ],
      body: SceneBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: AppColors.primaryDark, borderRadius: BorderRadius.circular(18)),
                child: TabBar(
                  controller: _tab,
                  indicator: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(14)),
                  labelColor: AppColors.primaryDark,
                  unselectedLabelColor: Colors.white.withValues(alpha: .75),
                  labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  dividerColor: Colors.transparent,
                  tabs: const [Tab(text: 'Upcoming'), Tab(text: 'Previous')],
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<SessionBooking>>(
                future: _future,
                builder: (c, s) {
                  if (s.connectionState != ConnectionState.done) return const LoadingView();
                  if (s.hasError) {
                    return FeedbackStateView(
                      icon: Icons.error_outline,
                      title: 'Could not load sessions',
                      message: s.error.toString(),
                      actionLabel: 'Retry',
                      onAction: _refresh,
                    );
                  }
                  final now = DateTime.now();
                  final all = s.data ?? [];
                  final upcoming = all.where((x) => x.startAt.isAfter(now)).toList()..sort((a, b) => a.startAt.compareTo(b.startAt));
                  final prev = all.where((x) => !x.startAt.isAfter(now)).toList()..sort((a, b) => b.startAt.compareTo(a.startAt));
                  return TabBarView(
                    controller: _tab,
                    children: [
                      RefreshIndicator(
                        onRefresh: _refresh,
                        child: _list(upcoming, 'No upcoming sessions', 'Your booked sessions will appear here.', isUpcoming: true),
                      ),
                      RefreshIndicator(
                        onRefresh: _refresh,
                        child: _list(prev, 'No previous sessions', 'Completed sessions will appear here.'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(List<SessionBooking> items, String emptyTitle, String emptyMsg, {bool isUpcoming = false}) {
    if (items.isEmpty) {
      return FeedbackStateView(
        icon: isUpcoming ? Icons.event_available_outlined : Icons.history_rounded,
        title: emptyTitle,
        message: emptyMsg,
        actionLabel: isUpcoming ? 'Find a trainer' : null,
        onAction: isUpcoming ? () => context.go('/member/trainers') : null,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (c, i) {
        final s = items[i];
        return AnimatedReveal(
          delay: Duration(milliseconds: i * 60),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
              boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 8))],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(gradient: isUpcoming ? AppColors.heroGradient : AppColors.cardSheen, borderRadius: BorderRadius.circular(14)),
                  child: Icon(Icons.fitness_center_rounded, color: isUpcoming ? AppColors.lime : AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(s.trainerName ?? 'Trainer', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                StatusBadge(s.status),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Expanded(child: Text(Formatters.dateTime(s.startAt), style: const TextStyle(fontWeight: FontWeight.w600))),
              ]),
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.schedule_rounded, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Text('Ends ${Formatters.time(s.endAt)}', style: const TextStyle(color: AppColors.textSecondary)),
              ]),
            ]),
          ),
        );
      },
    );
  }
}
