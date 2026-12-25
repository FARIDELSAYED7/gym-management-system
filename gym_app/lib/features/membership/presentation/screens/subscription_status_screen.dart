import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/decor/animated_reveal.dart';
import '../../../../shared/widgets/decor/scene_background.dart';
import '../../../../shared/widgets/feedback_state_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../data/membership_repository.dart';

class SubscriptionStatusScreen extends StatefulWidget {
  const SubscriptionStatusScreen({super.key});
  @override
  State<SubscriptionStatusScreen> createState() => _SubscriptionStatusScreenState();
}

class _SubscriptionStatusScreenState extends State<SubscriptionStatusScreen> {
  Subscription? _sub;
  bool _loading = true;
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
      _sub = await context.read<MembershipRepository>().getCurrentSubscription();
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      title: 'My Subscription',
      currentRoute: '/member/subscription',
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
            : _error != null
                ? FeedbackStateView(icon: Icons.error_outline, title: 'Could not load subscription', message: _error!, actionLabel: 'Retry', onAction: _load)
                : _sub == null
                    ? FeedbackStateView(icon: Icons.card_membership_outlined, title: 'No subscription', message: 'You have not requested a subscription yet.', actionLabel: 'Browse plans', onAction: () => context.go('/member/plans'))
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
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Row(children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(999)),
                                      child: const Text('ACTIVE MEMBERSHIP', style: TextStyle(color: AppColors.lime, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
                                    ),
                                    const Spacer(),
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(color: AppColors.lime.withValues(alpha: .18), borderRadius: BorderRadius.circular(16)),
                                      child: const Icon(Icons.workspace_premium_rounded, color: AppColors.lime),
                                    ),
                                  ]),
                                  const SizedBox(height: 20),
                                  Text(_sub!.planName, style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                                  const SizedBox(height: 10),
                                  Row(children: [
                                    Text(Formatters.money(_sub!.price, _sub!.currency), style: const TextStyle(color: AppColors.lime, fontSize: 24, fontWeight: FontWeight.w800)),
                                    const SizedBox(width: 12),
                                    StatusBadge(_sub!.status),
                                  ]),
                                ]),
                              ),
                            ),
                            const SizedBox(height: 18),
                            AnimatedReveal(
                              delay: const Duration(milliseconds: 80),
                              child: Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.border)),
                                child: Column(children: [
                                  _row(Icons.calendar_today_rounded, 'Requested', Formatters.date(_sub!.requestedAt)),
                                  const Divider(height: 1),
                                  _row(Icons.play_arrow_rounded, 'Start date', _sub!.startDate == null ? 'Pending activation' : Formatters.date(_sub!.startDate!)),
                                  const Divider(height: 1),
                                  _row(Icons.event_available_rounded, 'End date', _sub!.endDate == null ? 'Pending activation' : Formatters.date(_sub!.endDate!)),
                                ]),
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (_sub!.status == 'pending') ...[
                              AnimatedReveal(
                                delay: const Duration(milliseconds: 140),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: .12), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.warning.withValues(alpha: .35))),
                                  child: const Row(children: [
                                    Icon(Icons.info_outline_rounded, color: Color(0xFFB07A12)),
                                    SizedBox(width: 12),
                                    Expanded(child: Text('Your subscription is pending. Payment confirmation by admin is required before activation.', style: TextStyle(color: AppColors.text, height: 1.5, fontSize: 13))),
                                  ]),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                            AnimatedReveal(
                              delay: const Duration(milliseconds: 180),
                              child: AppButton(label: 'View payment history', variant: AppButtonVariant.secondary, icon: Icons.receipt_long_rounded, onPressed: () => context.go('/member/payments')),
                            ),
                            const SizedBox(height: 10),
                            AnimatedReveal(
                              delay: const Duration(milliseconds: 220),
                              child: AppButton(label: 'Subscription history', variant: AppButtonVariant.secondary, icon: Icons.history_rounded, onPressed: () => context.go('/member/subscriptions')),
                            ),
                            const SizedBox(height: 10),
                            AnimatedReveal(
                              delay: const Duration(milliseconds: 260),
                              child: AppButton(label: 'Back to home', variant: AppButtonVariant.secondary, icon: Icons.arrow_back_rounded, onPressed: () => context.go('/member/home')),
                            ),
                          ],
                        ),
                      ),
      ),
    );
  }

  Widget _row(IconData icon, String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(k, style: const TextStyle(color: AppColors.textSecondary))),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      );
}
