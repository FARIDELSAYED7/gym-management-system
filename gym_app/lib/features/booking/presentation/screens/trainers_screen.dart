import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/decor/animated_reveal.dart';
import '../../../../shared/widgets/decor/scene_background.dart';
import '../../../../shared/widgets/feedback_state_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../data/booking_repository.dart';

class TrainersScreen extends StatefulWidget {
  const TrainersScreen({super.key});
  @override
  State<TrainersScreen> createState() => _TrainersScreenState();
}

class _TrainersScreenState extends State<TrainersScreen> {
  late Future<List<TrainerProfile>> _future;
  String _q = '';

  static const _images = [
    'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?auto=format&fit=crop&w=800&q=80',
    'https://images.unsplash.com/photo-1594381898411-846e7d193883?auto=format&fit=crop&w=800&q=80',
    'https://images.unsplash.com/photo-1605296867304-46d5465a13f1?auto=format&fit=crop&w=800&q=80',
    'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&w=800&q=80',
  ];

  @override
  void initState() {
    super.initState();
    _future = context.read<BookingRepository>().getActiveTrainers();
  }

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      title: 'Trainers',
      currentRoute: '/member/trainers',
      items: const [
        NavItem('Home', Icons.home_rounded, '/member/home'),
        NavItem('Plans', Icons.card_membership_rounded, '/member/plans'),
        NavItem('Trainers', Icons.fitness_center_rounded, '/member/trainers'),
        NavItem('Sessions', Icons.calendar_month_rounded, '/member/sessions'),
        NavItem('Profile', Icons.person_rounded, '/member/profile'),
      ],
      body: SceneBackground(
        child: FutureBuilder<List<TrainerProfile>>(
          future: _future,
          builder: (c, s) {
            if (s.connectionState != ConnectionState.done) return const LoadingView();
            if (s.hasError) {
              return FeedbackStateView(
                icon: Icons.error_outline,
                title: 'Could not load trainers',
                message: s.error.toString(),
                actionLabel: 'Retry',
                onAction: () => setState(() => _future = context.read<BookingRepository>().getActiveTrainers()),
              );
            }
            final all = s.data ?? [];
            final items = all.where((t) => t.fullName.toLowerCase().contains(_q.toLowerCase()) || t.specialization.toLowerCase().contains(_q.toLowerCase())).toList();
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
              children: [
                AnimatedReveal(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Train with the best', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
                            SizedBox(height: 6),
                            Text('Expert coaches ready to push your limits.', style: TextStyle(color: Color(0xFFB9CFC3), height: 1.4)),
                          ]),
                        ),
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(color: AppColors.lime.withValues(alpha: .18), borderRadius: BorderRadius.circular(16)),
                          child: const Icon(Icons.fitness_center_rounded, color: AppColors.lime),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedReveal(
                  delay: const Duration(milliseconds: 80),
                  child: TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: 'Search trainers or specialty',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.border)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.primary, width: 1.4)),
                    ),
                    onChanged: (v) => setState(() => _q = v),
                  ),
                ),
                const SizedBox(height: 16),
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: FeedbackStateView(icon: Icons.person_search_outlined, title: 'No trainers found', message: 'Try a different search or check back later.'),
                  )
                else
                  ...List.generate(items.length, (i) {
                    final t = items[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: AnimatedReveal(
                        delay: Duration(milliseconds: 120 + i * 60),
                        child: _TrainerCard(
                          trainer: t,
                          imageUrl: _images[i % _images.length],
                          onTap: () => context.go('/member/trainers/${t.id}'),
                        ),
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

class _TrainerCard extends StatelessWidget {
  final TrainerProfile trainer;
  final String imageUrl;
  final VoidCallback onTap;
  const _TrainerCard({required this.trainer, required this.imageUrl, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
          boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: 0.06), blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: Stack(
                children: [
                  Image.network(
                    imageUrl,
                    height: 170,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorBuilder: (_, __, ___) => Container(
                      height: 170,
                      color: AppColors.primary.withValues(alpha: .12),
                      child: const Icon(Icons.person_rounded, size: 64, color: AppColors.primary),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withValues(alpha: 0.25)]),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(999)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.star_rounded, size: 14, color: Color(0xFFE5A43B)),
                        const SizedBox(width: 4),
                        const Text('Pro', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(trainer.fullName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(
                        trainer.specialization.isEmpty ? 'Personal Trainer' : trainer.specialization,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                      if ((trainer.bio ?? '').isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(trainer.bio!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.5)),
                      ],
                    ]),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.arrow_forward_rounded, color: AppColors.primaryDark),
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
