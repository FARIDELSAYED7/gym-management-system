import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/decor/animated_reveal.dart';
import '../../../../shared/widgets/decor/scene_background.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../../shared/models/app_role.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final user = auth.currentUser;
    final role = user?.role ?? AppRole.member;
    final route = switch (role) {
      AppRole.member => '/member/profile',
      AppRole.trainer => '/trainer/profile',
      AppRole.admin => '/admin/profile',
    };
    final items = switch (role) {
      AppRole.member => const [
          NavItem('Home', Icons.home_rounded, '/member/home'),
          NavItem('Plans', Icons.card_membership_rounded, '/member/plans'),
          NavItem('Trainers', Icons.fitness_center_rounded, '/member/trainers'),
          NavItem('Sessions', Icons.calendar_month_rounded, '/member/sessions'),
          NavItem('Profile', Icons.person_rounded, '/member/profile'),
        ],
      AppRole.trainer => const [
          NavItem('Home', Icons.home_rounded, '/trainer/home'),
          NavItem('Sessions', Icons.calendar_month_rounded, '/trainer/sessions'),
          NavItem('Availability', Icons.schedule_rounded, '/trainer/availability'),
          NavItem('Profile', Icons.person_rounded, '/trainer/profile'),
        ],
      AppRole.admin => const [
          NavItem('Dashboard', Icons.dashboard_rounded, '/admin/home'),
          NavItem('Members', Icons.people_rounded, '/admin/members'),
          NavItem('Trainers', Icons.fitness_center_rounded, '/admin/trainers'),
          NavItem('More', Icons.menu_rounded, '/admin/more'),
        ],
    };
    final initials = (user?.fullName ?? '?').trim().split(RegExp(r'\s+')).take(2).map((s) => s.isNotEmpty ? s[0].toUpperCase() : '').join();
    final shortcuts = switch (role) {
      AppRole.member => <_Shortcut>[
          const _Shortcut(Icons.workspace_premium_rounded, 'My subscription', '/member/subscription'),
          const _Shortcut(Icons.receipt_long_rounded, 'Payment history', '/member/payments'),
          const _Shortcut(Icons.history_rounded, 'Subscription history', '/member/subscriptions'),
          const _Shortcut(Icons.access_time_rounded, 'Gym hours', '/member/hours'),
        ],
      AppRole.trainer => const <_Shortcut>[
          _Shortcut(Icons.event_available_rounded, 'Assigned sessions', '/trainer/sessions'),
          _Shortcut(Icons.schedule_rounded, 'Availability', '/trainer/availability'),
          _Shortcut(Icons.access_time_rounded, 'Gym hours', '/trainer/hours'),
        ],
      AppRole.admin => const <_Shortcut>[
          _Shortcut(Icons.card_membership_rounded, 'Plans', '/admin/plans'),
          _Shortcut(Icons.payments_rounded, 'Payments', '/admin/payments'),
          _Shortcut(Icons.schedule_rounded, 'Gym schedule', '/admin/schedule'),
          _Shortcut(Icons.access_time_rounded, 'Gym hours', '/admin/hours'),
        ],
    };

    return RoleShell(
      title: 'Profile',
      currentRoute: route,
      items: items,
      body: SceneBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          children: [
            AnimatedReveal(
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: .22), blurRadius: 28, offset: const Offset(0, 16))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            gradient: AppColors.limeGradient,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [BoxShadow(color: AppColors.lime.withValues(alpha: .35), blurRadius: 22, offset: const Offset(0, 10))],
                          ),
                          child: Center(child: Text(initials, style: const TextStyle(color: AppColors.primaryDark, fontSize: 26, fontWeight: FontWeight.w800))),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(user?.fullName ?? 'Member', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Text(user?.email ?? '-', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: .72), fontSize: 13)),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(999)),
                              child: Text(user?.role.label ?? role.label, style: const TextStyle(color: AppColors.lime, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .8)),
                            ),
                          ]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            AnimatedReveal(
              delay: const Duration(milliseconds: 70),
              child: Row(children: [
                Expanded(child: _InfoCard(icon: Icons.phone_rounded, label: 'Phone', value: (user?.phone?.isNotEmpty ?? false) ? user!.phone! : 'Not set')),
                const SizedBox(width: 12),
                Expanded(child: _InfoCard(icon: Icons.verified_user_rounded, label: 'Status', value: user?.status ?? '-')),
              ]),
            ),
            const SizedBox(height: 22),
            AnimatedReveal(
              delay: const Duration(milliseconds: 120),
              child: Text('Quick links', style: Theme.of(context).textTheme.titleLarge),
            ),
            const SizedBox(height: 10),
            AnimatedReveal(
              delay: const Duration(milliseconds: 160),
              child: Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.border)),
                child: Column(
                  children: [
                    for (var i = 0; i < shortcuts.length; i++) ...[
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: .08), borderRadius: BorderRadius.circular(13)),
                          child: Icon(shortcuts[i].icon, color: AppColors.primary, size: 20),
                        ),
                        title: Text(shortcuts[i].label, style: const TextStyle(fontWeight: FontWeight.w700)),
                        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                        onTap: () => context.go(shortcuts[i].route),
                      ),
                      if (i != shortcuts.length - 1) const Divider(height: 1, indent: 16, endIndent: 16),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            AnimatedReveal(
              delay: const Duration(milliseconds: 200),
              child: AppButton(
                label: 'Sign out',
                variant: AppButtonVariant.danger,
                icon: Icons.logout_rounded,
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Sign out'),
                      content: const Text('Are you sure you want to sign out?'),
                      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sign out'))],
                    ),
                  );
                  if (ok != true || !context.mounted) return;
                  await context.read<AuthViewModel>().signOut();
                  if (context.mounted) context.go('/login');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoCard({required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
      child: Row(children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.lime.withValues(alpha: .28), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: AppColors.primary, size: 20)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        ])),
      ]),
    );
  }
}

class _Shortcut {
  final IconData icon;
  final String label;
  final String route;
  const _Shortcut(this.icon, this.label, this.route);
}
