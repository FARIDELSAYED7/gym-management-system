import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/decor/animated_reveal.dart';
import '../../../../shared/widgets/decor/scene_background.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../data/admin_repository.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});
  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  bool _loading = true;
  int members = 0, trainers = 0, pending = 0, activeSubs = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final repo = context.read<AdminRepository>();
      final m = await repo.getMembers();
      final t = await repo.getTrainers();
      final pays = await repo.getPayments(status: 'pending');
      final subs = await repo.getSubscriptions();
      members = m.length;
      trainers = t.length;
      pending = pays.length;
      activeSubs = subs.where((s) => s['status'] == 'active').length;
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      title: 'FORGE Admin',
      currentRoute: '/admin/home',
      items: const [
        NavItem('Dashboard', Icons.dashboard_rounded, '/admin/home'),
        NavItem('Members', Icons.people_rounded, '/admin/members'),
        NavItem('Trainers', Icons.fitness_center_rounded, '/admin/trainers'),
        NavItem('More', Icons.menu_rounded, '/admin/more'),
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
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: AppColors.heroGradient,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: .24), blurRadius: 28, offset: const Offset(0, 16))],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(999)),
                                  child: const Text('CONTROL CENTER', style: TextStyle(color: AppColors.lime, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
                                ),
                                const SizedBox(height: 12),
                                const Text('Club overview', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                                const SizedBox(height: 6),
                                const Text('Everything happening at your gym, at a glance.', style: TextStyle(color: Color(0xFFC6D9CE), fontSize: 13)),
                              ]),
                            ),
                            Container(width: 64, height: 64, decoration: BoxDecoration(color: AppColors.lime.withValues(alpha: .18), borderRadius: BorderRadius.circular(20)), child: const Icon(Icons.dashboard_customize_rounded, color: AppColors.lime, size: 30)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.35,
                      children: [
                        _StatCard(label: 'Members', value: '$members', icon: Icons.people_rounded, accent: AppColors.primary, onTap: () => context.go('/admin/members'), index: 0),
                        _StatCard(label: 'Trainers', value: '$trainers', icon: Icons.fitness_center_rounded, accent: const Color(0xFF2D7A5A), onTap: () => context.go('/admin/trainers'), index: 1),
                        _StatCard(label: 'Pending payments', value: '$pending', icon: Icons.payments_rounded, accent: const Color(0xFFB07A12), onTap: () => context.go('/admin/payments'), index: 2),
                        _StatCard(label: 'Active subs', value: '$activeSubs', icon: Icons.card_membership_rounded, accent: AppColors.primary, onTap: () => context.go('/admin/subscriptions'), index: 3),
                      ],
                    ),
                    const SizedBox(height: 22),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 180),
                      child: Text('Quick actions', style: Theme.of(context).textTheme.titleLarge),
                    ),
                    const SizedBox(height: 10),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 220),
                      child: _ActionRow(icon: Icons.payments_rounded, title: 'Review pending payments', subtitle: 'Approve or reject pending member payments', onTap: () => context.go('/admin/payments')),
                    ),
                    const SizedBox(height: 10),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 260),
                      child: _ActionRow(icon: Icons.card_membership_rounded, title: 'Manage plans', subtitle: 'Create and edit membership plans', onTap: () => context.go('/admin/plans')),
                    ),
                    const SizedBox(height: 10),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 300),
                      child: _ActionRow(icon: Icons.schedule_rounded, title: 'Gym schedule', subtitle: 'Publish weekly opening hours', onTap: () => context.go('/admin/schedule')),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;
  final int index;
  const _StatCard({required this.label, required this.value, required this.icon, required this.accent, required this.onTap, required this.index});

  @override
  Widget build(BuildContext context) {
    return AnimatedReveal(
      delay: Duration(milliseconds: 60 + index * 55),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 8))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Container(width: 42, height: 42, decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: accent, size: 20)),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
              const SizedBox(height: 2),
              Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ActionRow({required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
        child: Row(children: [
          Container(width: 46, height: 46, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: .08), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: AppColors.primary)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4)),
          ])),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
        ]),
      ),
    );
  }
}
