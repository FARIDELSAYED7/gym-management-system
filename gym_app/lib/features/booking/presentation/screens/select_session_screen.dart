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

class SelectSessionScreen extends StatefulWidget {
  final String trainerId;
  const SelectSessionScreen({super.key, required this.trainerId});
  @override
  State<SelectSessionScreen> createState() => _SelectSessionScreenState();
}

class _SelectSessionScreenState extends State<SelectSessionScreen> {
  TrainerProfile? _trainer;
  List<AvailabilitySlot> _slots = [];
  AvailabilitySlot? _selected;
  bool _loading = true;
  bool _submitting = false;
  String? _error;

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

  Future<void> _book() async {
    if (_selected == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select an available slot first.')));
      return;
    }
    setState(() => _submitting = true);
    try {
      await context.read<BookingRepository>().bookSession(trainerId: widget.trainerId, startAt: _selected!.startAt, endAt: _selected!.endAt);
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Session booked'),
          content: Text('Your session with ${_trainer?.fullName ?? 'the trainer'} is confirmed for ${Formatters.dateTime(_selected!.startAt)}.'),
          actions: [ElevatedButton(onPressed: () => Navigator.pop(c), child: const Text('View sessions'))],
        ),
      );
      if (mounted) context.go('/member/sessions');
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      await _load();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Select Session',
      fallbackRoute: '/member/trainers',
      body: _loading
          ? const LoadingView()
          : _error != null
              ? FeedbackStateView(icon: Icons.error_outline, title: 'Could not load availability', message: _error!, actionLabel: 'Retry', onAction: _load)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(gradient: AppColors.heroGradient, borderRadius: BorderRadius.circular(26)),
                      child: Row(children: [
                        Container(
                          width: 54, height: 54,
                          decoration: BoxDecoration(color: AppColors.lime.withValues(alpha: .18), borderRadius: BorderRadius.circular(16)),
                          child: const Icon(Icons.event_available_rounded, color: AppColors.lime, size: 26),
                        ),
                        const SizedBox(width: 14),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Book with ${_trainer?.fullName ?? 'trainer'}', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text('Choose a time that works for you.', style: TextStyle(color: Colors.white.withValues(alpha: .75), fontSize: 13)),
                        ])),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: AppColors.lime.withValues(alpha: .18), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.lime.withValues(alpha: .5))),
                      child: const Row(children: [
                        Icon(Icons.info_outline_rounded, size: 18, color: AppColors.primary),
                        SizedBox(width: 10),
                        Expanded(child: Text('Booking requires an active membership.', style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w600, fontSize: 13))),
                      ]),
                    ),
                    const SizedBox(height: 18),
                    Row(children: [
                      Text('Available slots (${_slots.length})', style: Theme.of(context).textTheme.titleLarge),
                      const Spacer(),
                      IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded)),
                    ]),
                    const SizedBox(height: 10),
                    if (_slots.isEmpty)
                      FeedbackStateView(icon: Icons.event_busy_outlined, title: 'No available slots', message: 'This trainer has no published availability right now. Please choose another trainer or check back later.', actionLabel: 'Back to trainers', onAction: () => context.go('/member/trainers'))
                    else
                      ...List.generate(_slots.length, (i) {
                        final s = _slots[i];
                        final selected = _selected?.id == s.id;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => setState(() => _selected = s),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: selected ? AppColors.primary : Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 2 : 1),
                                    boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 8))],
                                  ),
                                  child: Row(children: [
                                    Icon(selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, color: selected ? AppColors.lime : AppColors.textSecondary),
                                    const SizedBox(width: 12),
                                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text(Formatters.dayDate(s.startAt), style: TextStyle(color: selected ? Colors.white : AppColors.text, fontWeight: FontWeight.w800, fontSize: 15)),
                                      const SizedBox(height: 4),
                                      Text('${Formatters.time(s.startAt)} - ${Formatters.time(s.endAt)}', style: TextStyle(color: selected ? Colors.white.withValues(alpha: .75) : AppColors.textSecondary, fontSize: 13)),
                                    ])),
                                    if (selected)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(999)),
                                        child: const Text('SELECTED', style: TextStyle(color: AppColors.primaryDark, fontSize: 10, fontWeight: FontWeight.w800)),
                                      ),
                                  ]),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    const SizedBox(height: 20),
                    if (_slots.isNotEmpty) ...[
                      AppButton(label: 'Confirm booking', loading: _submitting, onPressed: _submitting ? null : _book, icon: Icons.check_rounded),
                      const SizedBox(height: 10),
                      AppButton(label: 'Back to trainer', variant: AppButtonVariant.secondary, onPressed: () => context.go('/member/trainers/${widget.trainerId}')),
                    ],
                  ],
                ),
    );
  }
}
