import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/decor/animated_reveal.dart';
import '../../../../shared/widgets/decor/scene_background.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../data/trainer_repository.dart';
import '../../../booking/data/booking_repository.dart';

class TrainerHomeScreen extends StatefulWidget {
  const TrainerHomeScreen({super.key});
  @override
  State<TrainerHomeScreen> createState() => _TrainerHomeScreenState();
}

class _TrainerHomeScreenState extends State<TrainerHomeScreen> {
  List<SessionBooking> _sessions = [];
  bool _loading = true;

  static const _heroImage = 'https://images.unsplash.com/photo-1594381898411-846e7d193883?auto=format&fit=crop&w=1200&q=80';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _sessions = await context.read<TrainerRepository>().getAssignedSessions();
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthViewModel>().currentUser?.fullName.split(' ').first ?? 'Coach';
    final now = DateTime.now();
    final upcoming = _sessions.where((s) => s.startAt.isAfter(now)).toList()..sort((a, b) => a.startAt.compareTo(b.startAt));
    return RoleShell(
      title: 'FORGE Coach',
      currentRoute: '/trainer/home',
      items: const [
        NavItem('Home', Icons.home_rounded, '/trainer/home'),
        NavItem('Sessions', Icons.calendar_month_rounded, '/trainer/sessions'),
        NavItem('Availability', Icons.schedule_rounded, '/trainer/availability'),
        NavItem('Profile', Icons.person_rounded, '/trainer/profile'),
      ],
      body: SceneBackground(
        child: _loading
            ? const LoadingView()
            : RefreshIndicator(
                onRefresh: _load,
                color: AppColors.primary,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                  children: [
                    AnimatedReveal(
                      child: Container(
                        height: 200,
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: .24), blurRadius: 28, offset: const Offset(0, 16))]),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(30),
                          child: Stack(fit: StackFit.expand, children: [
                            Image.network(_heroImage, fit: BoxFit.cover, alignment: const Alignment(0, -0.3), errorBuilder: (_, __, ___) => Container(color: AppColors.primary)),
                            Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.primaryDark.withValues(alpha: .82), AppColors.primary.withValues(alpha: .4)]))),
                            Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(999)),
                                  child: const Text('COACH DASHBOARD', style: TextStyle(color: AppColors.lime, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
                                ),
                                const Spacer(),
                                Text('Hey, $name 👋', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
                                const SizedBox(height: 6),
                                Text('${upcoming.length} upcoming session${upcoming.length == 1 ? '' : 's'} on your calendar', style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 14)),
                              ]),
                            ),
                          ]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 80),
                      child: Row(children: [
                        Expanded(child: _Stat(icon: Icons.event_available_rounded, label: 'Sessions', value: '${upcoming.length}', onTap: () => context.go('/trainer/sessions'))),
                        const SizedBox(width: 12),
                        Expanded(child: _Stat(icon: Icons.schedule_rounded, label: 'Availability', value: 'Manage', onTap: () => context.go('/trainer/availability'))),
                      ]),
                    ),
                    const SizedBox(height: 22),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 130),
                      child: Row(children: [
                        Expanded(child: Text('Next sessions', style: Theme.of(context).textTheme.titleLarge)),
                        TextButton(onPressed: () => context.go('/trainer/sessions'), child: const Text('See all')),
                      ]),
                    ),
                    const SizedBox(height: 10),
                    if (upcoming.isEmpty)
                      AnimatedReveal(
                        delay: const Duration(milliseconds: 180),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.border)),
                          child: const Row(children: [Icon(Icons.event_available_outlined, color: AppColors.textSecondary), SizedBox(width: 12), Expanded(child: Text('No upcoming assigned sessions.', style: TextStyle(color: AppColors.textSecondary)))]),
                        ),
                      )
                    else
                      ...List.generate(upcoming.take(4).length, (i) {
                        final s = upcoming[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AnimatedReveal(
                            delay: Duration(milliseconds: 180 + i * 60),
                            child: GestureDetector(
                              onTap: () => context.go('/trainer/sessions'),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
                                child: Row(children: [
                                  Container(width: 46, height: 46, decoration: BoxDecoration(gradient: AppColors.heroGradient, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.person_rounded, color: AppColors.lime)),
                                  const SizedBox(width: 12),
                                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(s.memberName ?? 'Member', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                                    const SizedBox(height: 4),
                                    Text(Formatters.dateTime(s.startAt), style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                  ])),
                                  const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                                ]),
                              ),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  const _Stat({required this.icon, required this.label, required this.value, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.border), boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: .05), blurRadius: 16, offset: const Offset(0, 8))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.lime.withValues(alpha: .28), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: AppColors.primary, size: 20)),
          const SizedBox(height: 14),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}
