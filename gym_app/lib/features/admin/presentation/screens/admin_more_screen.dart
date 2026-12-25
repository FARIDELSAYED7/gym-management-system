import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/decor/animated_reveal.dart';
import '../../../../shared/widgets/decor/scene_background.dart';
import '../../../../shared/widgets/role_shell.dart';

class AdminMoreScreen extends StatelessWidget {
  const AdminMoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tiles = <_Tile>[
      const _Tile(Icons.card_membership_rounded, 'Membership Plans', 'Create & edit plans', '/admin/plans'),
      const _Tile(Icons.subscriptions_rounded, 'Subscriptions', 'Manage member subs', '/admin/subscriptions'),
      const _Tile(Icons.payments_rounded, 'Payments', 'Review & confirm payments', '/admin/payments'),
      const _Tile(Icons.schedule_rounded, 'Gym Schedule', 'Weekly opening hours', '/admin/schedule'),
      const _Tile(Icons.access_time_rounded, 'Gym Hours', 'Published hours view', '/admin/hours'),
      const _Tile(Icons.person_rounded, 'Profile', 'Your account & sign out', '/admin/profile'),
    ];
    return RoleShell(
      title: 'More',
      currentRoute: '/admin/more',
      items: const [
        NavItem('Dashboard', Icons.dashboard_rounded, '/admin/home'),
        NavItem('Members', Icons.people_rounded, '/admin/members'),
        NavItem('Trainers', Icons.fitness_center_rounded, '/admin/trainers'),
        NavItem('More', Icons.menu_rounded, '/admin/more'),
      ],
      body: SceneBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          children: [
            AnimatedReveal(
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(999)),
                      child: const Text('MANAGE', style: TextStyle(color: AppColors.lime, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
                    ),
                    const SizedBox(height: 12),
                    const Text('Everything else', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
                    const SizedBox(height: 6),
                    Text('All club management tools in one place.', style: TextStyle(color: Colors.white.withValues(alpha: .75), fontSize: 13)),
                  ])),
                  Container(width: 56, height: 56, decoration: BoxDecoration(color: AppColors.lime.withValues(alpha: .18), borderRadius: BorderRadius.circular(18)), child: const Icon(Icons.apps_rounded, color: AppColors.lime, size: 26)),
                ]),
              ),
            ),
            const SizedBox(height: 18),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.15,
              children: [
                for (var i = 0; i < tiles.length; i++)
                  AnimatedReveal(
                    delay: Duration(milliseconds: 60 + i * 50),
                    child: _TileCard(tile: tiles[i], onTap: () => context.go(tiles[i].route)),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            AnimatedReveal(
              delay: const Duration(milliseconds: 360),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
                child: const Row(children: [
                  Icon(Icons.tune_rounded, color: AppColors.primary),
                  SizedBox(width: 12),
                  Expanded(child: Text('Tip: tap the tune icon at the top of any screen to customize background effects & animations.', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.5))),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile {
  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  const _Tile(this.icon, this.title, this.subtitle, this.route);
}

class _TileCard extends StatelessWidget {
  final _Tile tile;
  final VoidCallback onTap;
  const _TileCard({required this.tile, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
          boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 8))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: .09), borderRadius: BorderRadius.circular(14)), child: Icon(tile.icon, color: AppColors.primary, size: 22)),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tile.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 4),
            Text(tile.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, height: 1.3)),
          ]),
        ]),
      ),
    );
  }
}
