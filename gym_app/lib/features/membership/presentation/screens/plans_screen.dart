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
import '../../data/membership_repository.dart';

class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});
  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  late Future<List<Plan>> _future;
  String _query = '';
  @override
  void initState() {
    super.initState();
    _future = context.read<MembershipRepository>().getActivePlans();
  }

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      title: 'Membership Plans',
      currentRoute: '/member/plans',
      items: const [
        NavItem('Home', Icons.home_rounded, '/member/home'),
        NavItem('Plans', Icons.card_membership_rounded, '/member/plans'),
        NavItem('Trainers', Icons.fitness_center_rounded, '/member/trainers'),
        NavItem('Sessions', Icons.calendar_month_rounded, '/member/sessions'),
        NavItem('Profile', Icons.person_rounded, '/member/profile'),
      ],
      body: SceneBackground(
        child: FutureBuilder<List<Plan>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) return const LoadingView();
            if (snap.hasError) {
              return FeedbackStateView(
                icon: Icons.error_outline,
                title: 'Could not load plans',
                message: snap.error.toString(),
                actionLabel: 'Retry',
                onAction: () => setState(() => _future = context.read<MembershipRepository>().getActivePlans()),
              );
            }
            final all = snap.data ?? [];
            final plans = all.where((p) => p.name.toLowerCase().contains(_query.toLowerCase()) || p.facilities.join(' ').toLowerCase().contains(_query.toLowerCase())).toList();
            if (all.isEmpty) {
              return const FeedbackStateView(icon: Icons.inbox_outlined, title: 'No plans available', message: 'There are no active membership plans right now.');
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
              children: [
                AnimatedReveal(
                  child: Container(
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
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: .1), borderRadius: BorderRadius.circular(999)),
                              child: const Text('LEVEL UP', style: TextStyle(color: AppColors.lime, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
                            ),
                            const SizedBox(height: 12),
                            const Text('Choose your\npower plan', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, height: 1.1, letterSpacing: -0.5)),
                            const SizedBox(height: 8),
                            Text('Flexible memberships built around your goals.', style: TextStyle(color: Colors.white.withValues(alpha: .75), height: 1.5)),
                          ]),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(color: AppColors.lime.withValues(alpha: .15), borderRadius: BorderRadius.circular(24)),
                          child: const Icon(Icons.workspace_premium_rounded, color: AppColors.lime, size: 36),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                if (all.length > 1) ...[
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: 'Search plans or facilities',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.border)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.primary, width: 1.4)),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (plans.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: FeedbackStateView(icon: Icons.search_off_rounded, title: 'No matching plans', message: 'Try a different search term.'),
                  ),
                ...List.generate(plans.length, (i) {
                  final p = plans[i];
                  final featured = i == 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: AnimatedReveal(
                      delay: Duration(milliseconds: 80 + i * 70),
                      child: _PlanCard(plan: p, featured: featured, onTap: () => context.go('/member/plans/${p.id}')),
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final Plan plan;
  final bool featured;
  final VoidCallback onTap;
  const _PlanCard({required this.plan, required this.featured, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = featured ? Colors.white : AppColors.text;
    final sub = featured ? Colors.white.withValues(alpha: .75) : AppColors.textSecondary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: featured ? AppColors.heroGradient : AppColors.cardSheen,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: featured ? Colors.white.withValues(alpha: .1) : AppColors.border),
          boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: featured ? 0.22 : 0.06), blurRadius: 24, offset: const Offset(0, 12))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (featured)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(999)),
                    child: const Text('POPULAR', style: TextStyle(color: AppColors.primaryDark, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
                  ),
                const Spacer(),
                Icon(Icons.arrow_outward_rounded, color: featured ? AppColors.lime : AppColors.primary),
              ],
            ),
            if (featured) const SizedBox(height: 14),
            Text(plan.name, style: TextStyle(color: fg, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(Formatters.money(plan.price, plan.currency), style: TextStyle(color: featured ? AppColors.lime : AppColors.primary, fontSize: 26, fontWeight: FontWeight.w800)),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('/ ${plan.durationDays} days', style: TextStyle(color: sub, fontSize: 13, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in plan.facilities.take(3))
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: featured ? Colors.white.withValues(alpha: 0.1) : AppColors.background,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: featured ? Colors.white.withValues(alpha: 0.12) : AppColors.border),
                    ),
                    child: Text(f, style: TextStyle(color: featured ? Colors.white : AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
