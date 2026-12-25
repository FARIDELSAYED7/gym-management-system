import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/decor/animated_reveal.dart';
import '../../../../shared/widgets/decor/scene_background.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../membership/data/membership_repository.dart';
import '../../../booking/data/booking_repository.dart';

class MemberHomeScreen extends StatefulWidget {
  const MemberHomeScreen({super.key});
  @override
  State<MemberHomeScreen> createState() => _MemberHomeScreenState();
}

class _MemberHomeScreenState extends State<MemberHomeScreen> {
  Subscription? _sub;
  SessionBooking? _next;
  bool _loading = true;
  String? _error;
  final Set<int> _completedDays = {1, 3};
  final int _weeklyGoal = 4;

  static const _heroImage =
      'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?auto=format&fit=crop&w=1200&q=80';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final mrepo = context.read<MembershipRepository>();
      final brepo = context.read<BookingRepository>();
      final sub = await mrepo.getCurrentSubscription();
      final sessions = await brepo.getMyMemberSessions();
      SessionBooking? next;
      final now = DateTime.now();
      for (final s in sessions.where((s) => s.startAt.isAfter(now)).toList()..sort((a, b) => a.startAt.compareTo(b.startAt))) {
        next = s;
        break;
      }
      setState(() {
        _sub = sub;
        _next = next;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().currentUser;
    final name = (user?.fullName.split(' ').first) ?? 'Member';
    return RoleShell(
      title: 'FORGE',
      currentRoute: '/member/home',
      items: const [
        NavItem('Home', Icons.home_rounded, '/member/home'),
        NavItem('Plans', Icons.card_membership_rounded, '/member/plans'),
        NavItem('Trainers', Icons.fitness_center_rounded, '/member/trainers'),
        NavItem('Sessions', Icons.calendar_month_rounded, '/member/sessions'),
        NavItem('Profile', Icons.person_rounded, '/member/profile'),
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
                    if (_error != null)
                      Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(_error!, style: const TextStyle(color: AppColors.error))),
                    AnimatedReveal(
                      child: _HeroBanner(name: name, imageUrl: _heroImage, onBrowse: () => context.go('/member/plans')),
                    ),
                    const SizedBox(height: 18),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 80),
                      child: Row(
                        children: [
                          Expanded(child: _MetricCard(icon: Icons.local_fire_department_rounded, label: 'Status', value: _sub == null ? 'No plan' : _sub!.status, accent: AppColors.lime)),
                          const SizedBox(width: 12),
                          Expanded(child: _MetricCard(icon: Icons.calendar_today_rounded, label: 'Next', value: _next == null ? 'No session' : Formatters.shortDate(_next!.startAt), accent: const Color(0xFF8FD9B6))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 120),
                      child: _WeeklyGoalCard(
                        completed: _completedDays,
                        goal: _weeklyGoal,
                        onToggle: (day) => setState(() {
                          if (_completedDays.contains(day)) {
                            _completedDays.remove(day);
                          } else {
                            _completedDays.add(day);
                          }
                        }),
                      ),
                    ),
                    const SizedBox(height: 22),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 160),
                      child: _SectionTitle(title: 'Your membership', action: 'Manage', onTap: () => context.go('/member/subscription')),
                    ),
                    const SizedBox(height: 10),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 180),
                      child: AppCard(
                        padding: const EdgeInsets.all(20),
                        child: _sub == null
                            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(children: [
                                  Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(color: AppColors.lime.withValues(alpha: .25), borderRadius: BorderRadius.circular(14)),
                                    child: const Icon(Icons.card_membership_rounded, color: AppColors.primary),
                                  ),
                                  const SizedBox(width: 14),
                                  const Expanded(child: Text('No active subscription', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                                ]),
                                const SizedBox(height: 12),
                                const Text('Choose a plan that fits your goals and unlock trainer bookings.', style: TextStyle(color: AppColors.textSecondary, height: 1.5)),
                                const SizedBox(height: 16),
                                SizedBox(
                                  height: 46,
                                  child: ElevatedButton(onPressed: () => context.go('/member/plans'), child: const Text('Browse plans')),
                                ),
                              ])
                            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(children: [
                                  Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(gradient: AppColors.heroGradient, borderRadius: BorderRadius.circular(14)),
                                    child: const Icon(Icons.workspace_premium_rounded, color: AppColors.lime),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(child: Text(_sub!.planName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17))),
                                  StatusBadge(_sub!.status),
                                ]),
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(14)),
                                  child: Row(children: [
                                    const Icon(Icons.event_available_rounded, size: 18, color: AppColors.primary),
                                    const SizedBox(width: 10),
                                    Text(
                                      _sub!.endDate == null ? 'Pending activation' : 'Renews/ends ${Formatters.date(_sub!.endDate!)}',
                                      style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                                    ),
                                  ]),
                                ),
                              ]),
                      ),
                    ),
                    const SizedBox(height: 22),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 220),
                      child: _SectionTitle(title: 'Quick actions'),
                    ),
                    const SizedBox(height: 10),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 260),
                      child: Row(
                        children: [
                          Expanded(child: _QuickAction(icon: Icons.card_membership_rounded, label: 'Plans', color: AppColors.primary, onTap: () => context.go('/member/plans'))),
                          const SizedBox(width: 12),
                          Expanded(child: _QuickAction(icon: Icons.fitness_center_rounded, label: 'Trainers', color: const Color(0xFF2D7A5A), onTap: () => context.go('/member/trainers'))),
                          const SizedBox(width: 12),
                          Expanded(child: _QuickAction(icon: Icons.schedule_rounded, label: 'Hours', color: const Color(0xFF3D6B5A), onTap: () => context.go('/member/hours'))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 300),
                      child: _SectionTitle(title: 'Next session', action: 'See all', onTap: () => context.go('/member/sessions')),
                    ),
                    const SizedBox(height: 10),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 340),
                      child: AppCard(
                        onTap: () => context.go('/member/sessions'),
                        child: _next == null
                            ? Row(children: [
                                Container(
                                  width: 52, height: 52,
                                  decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(16)),
                                  child: const Icon(Icons.calendar_today_rounded, color: AppColors.textSecondary),
                                ),
                                const SizedBox(width: 14),
                                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('No upcoming sessions', style: TextStyle(fontWeight: FontWeight.w700)),
                                  SizedBox(height: 4),
                                  Text('Book a trainer and get moving.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                ])),
                                const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                              ])
                            : Row(children: [
                                Container(
                                  width: 52, height: 52,
                                  decoration: BoxDecoration(gradient: AppColors.limeGradient, borderRadius: BorderRadius.circular(16)),
                                  child: const Icon(Icons.bolt_rounded, color: AppColors.primaryDark),
                                ),
                                const SizedBox(width: 14),
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(_next!.trainerName ?? 'Trainer', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                                  const SizedBox(height: 4),
                                  Text(Formatters.dateTime(_next!.startAt), style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                ])),
                                const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                              ]),
                      ),
                    ),
                    const SizedBox(height: 22),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 380),
                      child: _SectionTitle(title: 'Discover'),
                    ),
                    const SizedBox(height: 10),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 420),
                      child: _DiscoverCard(
                        imageUrl: 'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?auto=format&fit=crop&w=1200&q=80',
                        title: 'Find your trainer',
                        subtitle: 'Expert coaching tailored to your goals',
                        onTap: () => context.go('/member/trainers'),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final String name;
  final String imageUrl;
  final VoidCallback onBrowse;
  const _HeroBanner({required this.name, required this.imageUrl, required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 210,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: 0.25), blurRadius: 30, offset: const Offset(0, 18))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: AppColors.primary)),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryDark.withValues(alpha: 0.82), AppColors.primary.withValues(alpha: 0.35)],
                ),
              ),
            ),
            Positioned(right: -20, top: -20, child: Container(width: 140, height: 140, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 24)))),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999), border: Border.all(color: Colors.white.withValues(alpha: 0.12))),
                    child: const Text('MEMBER DASHBOARD', style: TextStyle(color: AppColors.lime, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
                  ),
                  const Spacer(),
                  Text('Hi, $name 👋', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                  const SizedBox(height: 6),
                  Text('Ready to crush today\'s goals?', style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 14)),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: onBrowse,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(14)),
                      child: const Row(mainAxisSize: MainAxisSize.min, children: [
                        Text('Browse plans', style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w800, fontSize: 13)),
                        SizedBox(width: 6),
                        Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.primaryDark),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  const _MetricCard({required this.icon, required this.label, required this.value, required this.accent});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: accent.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            ]),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onTap;
  const _SectionTitle({required this.title, this.action, this.onTap});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
        if (action != null)
          GestureDetector(onTap: onTap, child: Text(action!, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 13))),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
          boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: 0.05), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 10),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _DiscoverCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _DiscoverCard({required this.imageUrl, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: 0.18), blurRadius: 24, offset: const Offset(0, 12))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: AppColors.primary)),
              Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [AppColors.primaryDark.withValues(alpha: 0.85), AppColors.primaryDark.withValues(alpha: 0.15)]))),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
                  ],
                ),
              ),
              Positioned(
                right: 18,
                bottom: 18,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.arrow_forward_rounded, color: AppColors.primaryDark),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeeklyGoalCard extends StatelessWidget {
  final Set<int> completed;
  final int goal;
  final ValueChanged<int> onToggle;
  const _WeeklyGoalCard({required this.completed, required this.goal, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final progress = (completed.length / goal).clamp(0.0, 1.0);
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: 0.05), blurRadius: 18, offset: const Offset(0, 10))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: AppColors.limeGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: AppColors.lime.withValues(alpha: .4), blurRadius: 16, offset: const Offset(0, 8))],
            ),
            child: Stack(alignment: Alignment.center, children: [
              Text('${completed.length}/$goal', style: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w800, fontSize: 13)),
            ]),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Weekly workout goal', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              SizedBox(height: 4),
              Text('Tap a day to log your training', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ]),
          ),
          const Icon(Icons.emoji_events_outlined, color: AppColors.primary),
        ]),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: AppColors.background,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < 7; i++)
              GestureDetector(
                onTap: () => onToggle(i + 1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: 38,
                  height: 42,
                  decoration: BoxDecoration(
                    color: completed.contains(i + 1) ? AppColors.primary : AppColors.background,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: completed.contains(i + 1) ? AppColors.primary : AppColors.border),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(labels[i], style: TextStyle(color: completed.contains(i + 1) ? AppColors.lime : AppColors.textSecondary, fontWeight: FontWeight.w700, fontSize: 11)),
                    if (completed.contains(i + 1))
                      const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.check_rounded, size: 12, color: Colors.white)),
                  ]),
                ),
              ),
          ],
        ),
      ]),
    );
  }
}
