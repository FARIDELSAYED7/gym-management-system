import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/detail_scaffold.dart';
import '../../../../shared/widgets/feedback_state_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../data/booking_repository.dart';

class TrainerProfileScreen extends StatefulWidget {
  final String trainerId;
  const TrainerProfileScreen({super.key, required this.trainerId});
  @override
  State<TrainerProfileScreen> createState() => _TrainerProfileScreenState();
}

class _TrainerProfileScreenState extends State<TrainerProfileScreen> {
  TrainerProfile? _trainer;
  List<AvailabilitySlot> _slots = [];
  bool _loading = true;
  String? _error;

  static const _images = [
    'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1594381898411-846e7d193883?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1605296867304-46d5465a13f1?auto=format&fit=crop&w=1200&q=80',
  ];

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
      final repo = context.read<BookingRepository>();
      _trainer = await repo.getTrainer(widget.trainerId);
      _slots = await repo.getTrainerAvailability(widget.trainerId);
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = _images[widget.trainerId.hashCode.abs() % _images.length];
    return DetailScaffold(
      title: 'Trainer Profile',
      fallbackRoute: '/member/trainers',
      body: _loading
          ? const LoadingView()
          : _error != null
              ? FeedbackStateView(icon: Icons.error_outline, title: 'Could not load trainer', message: _error!, actionLabel: 'Retry', onAction: _load)
              : _trainer == null
                  ? FeedbackStateView(icon: Icons.person_off_outlined, title: 'Trainer not found', message: 'This trainer is not available.', actionLabel: 'Back to trainers', onAction: () => context.go('/member/trainers'))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                      children: [
                        // Hero image card
                        Container(
                          height: 280,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: .22), blurRadius: 28, offset: const Offset(0, 16))],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(30),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(image, fit: BoxFit.cover, alignment: Alignment.topCenter,
                                    errorBuilder: (_, __, ___) => Container(color: AppColors.primary, child: const Icon(Icons.person, size: 80, color: Colors.white54))),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, AppColors.primaryDark.withValues(alpha: .85)], stops: const [0.35, 1.0]),
                                  ),
                                ),
                                Positioned(
                                  left: 20,
                                  right: 20,
                                  bottom: 20,
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(999)),
                                      child: Text(
                                        _trainer!.specialization.isEmpty ? 'PERSONAL TRAINER' : _trainer!.specialization.toUpperCase(),
                                        style: const TextStyle(color: AppColors.primaryDark, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(_trainer!.fullName, style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                                    const SizedBox(height: 6),
                                    Row(children: [
                                      const Icon(Icons.verified_rounded, color: AppColors.lime, size: 16),
                                      const SizedBox(width: 6),
                                      Text('Certified coach', style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 13)),
                                      const Spacer(),
                                      _pill(Icons.event_available_rounded, '${_slots.length} slots'),
                                    ]),
                                  ]),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        // Stats row
                        Row(children: [
                          Expanded(child: _InfoTile(icon: Icons.fitness_center_rounded, label: 'Focus', value: _trainer!.specialization.isEmpty ? 'General' : _trainer!.specialization)),
                          const SizedBox(width: 12),
                          Expanded(child: _InfoTile(icon: Icons.bolt_rounded, label: 'Status', value: _trainer!.isActive ? 'Active' : 'Away')),
                        ]),
                        const SizedBox(height: 18),
                        if ((_trainer!.bio ?? '').isNotEmpty) ...[
                          Text('About', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.border)),
                            child: Text(_trainer!.bio!, style: const TextStyle(color: AppColors.textSecondary, height: 1.7)),
                          ),
                          const SizedBox(height: 18),
                        ],
                        Row(children: [
                          Expanded(child: Text('Available slots', style: Theme.of(context).textTheme.titleLarge)),
                          TextButton.icon(onPressed: _load, icon: const Icon(Icons.refresh_rounded, size: 18), label: const Text('Refresh')),
                        ]),
                        const SizedBox(height: 8),
                        if (_slots.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
                            child: const Row(children: [
                              Icon(Icons.event_busy_outlined, color: AppColors.textSecondary),
                              SizedBox(width: 12),
                              Expanded(child: Text('No published availability right now. Please check back later.', style: TextStyle(color: AppColors.textSecondary, height: 1.5))),
                            ]),
                          )
                        else
                          ..._slots.take(6).map((s) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
                                  child: Row(children: [
                                    Container(
                                      width: 44, height: 44,
                                      decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: .08), borderRadius: BorderRadius.circular(14)),
                                      child: const Icon(Icons.schedule_rounded, color: AppColors.primary),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text(Formatters.dayDate(s.startAt), style: const TextStyle(fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 2),
                                      Text('${Formatters.time(s.startAt)} - ${Formatters.time(s.endAt)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                    ])),
                                    const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                                  ]),
                                ),
                              )),
                        const SizedBox(height: 20),
                        AppButton(label: 'Book a session', icon: Icons.calendar_month_rounded, onPressed: () => context.go('/member/book/${widget.trainerId}')),
                        const SizedBox(height: 10),
                        AppButton(label: 'Back to trainers', variant: AppButtonVariant.secondary, onPressed: () => context.go('/member/trainers')),
                      ],
                    ),
    );
  }

  Widget _pill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: .14), borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: Colors.white),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoTile({required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
      child: Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.lime.withValues(alpha: .25), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: AppColors.primary, size: 20)),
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
