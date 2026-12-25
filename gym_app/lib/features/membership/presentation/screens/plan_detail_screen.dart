import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/detail_scaffold.dart';
import '../../../../shared/widgets/feedback_state_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../data/membership_repository.dart';

class PlanDetailScreen extends StatefulWidget {
  final String planId;
  const PlanDetailScreen({super.key, required this.planId});
  @override
  State<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends State<PlanDetailScreen> {
  Plan? _plan;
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
      _plan = await context.read<MembershipRepository>().getPlan(widget.planId);
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _confirm() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Confirm subscription'),
        content: Text('Request ${_plan?.name ?? 'this plan'}? A pending payment will be created and admin confirmation is required.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Confirm')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _submitting = true);
    try {
      await context.read<MembershipRepository>().requestSubscription(widget.planId);
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Subscription requested'),
          content: const Text('Your subscription is pending. Payment is pending admin confirmation.'),
          actions: [ElevatedButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
        ),
      );
      if (mounted) context.go('/member/subscription');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Plan Details',
      fallbackRoute: '/member/plans',
      body: _loading
          ? const LoadingView()
          : _error != null
              ? FeedbackStateView(icon: Icons.error_outline, title: 'Could not load plan', message: _error!, actionLabel: 'Retry', onAction: _load)
              : _plan == null
                  ? FeedbackStateView(icon: Icons.inbox_outlined, title: 'Plan not found', message: 'This plan is unavailable.', actionLabel: 'Back to plans', onAction: () => context.go('/member/plans'))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                      children: [
                        _PlanHero(plan: _plan!),
                        const SizedBox(height: 18),
                        Text('What\'s included', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              for (var i = 0; i < _plan!.facilities.length; i++) ...[
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(color: AppColors.lime.withValues(alpha: .3), borderRadius: BorderRadius.circular(10)),
                                        child: const Icon(Icons.check_rounded, size: 18, color: AppColors.primary),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(child: Text(_plan!.facilities[i], style: const TextStyle(fontWeight: FontWeight.w600))),
                                      const Text('Included', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                if (i != _plan!.facilities.length - 1) const Divider(height: 1),
                              ],
                              if (_plan!.facilities.isEmpty)
                                const Padding(padding: EdgeInsets.all(16), child: Text('Contact staff for facility details.', style: TextStyle(color: AppColors.textSecondary))),
                            ],
                          ),
                        ),
                        if (_plan!.description.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Text('About this plan', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.border)),
                            child: Text(_plan!.description, style: const TextStyle(color: AppColors.textSecondary, height: 1.7)),
                          ),
                        ],
                        const SizedBox(height: 24),
                        if (!_plan!.isActive) ...[
                          const FeedbackStateView(icon: Icons.block_outlined, title: 'Plan unavailable', message: 'This plan is no longer active. Please choose another plan.'),
                          const SizedBox(height: 12),
                          AppButton(label: 'Back to plans', variant: AppButtonVariant.secondary, onPressed: () => context.go('/member/plans')),
                        ] else ...[
                          AppButton(label: 'Subscribe to this plan', loading: _submitting, onPressed: _submitting ? null : _confirm, icon: Icons.bolt_rounded),
                          const SizedBox(height: 12),
                          AppButton(label: 'Back to plans', variant: AppButtonVariant.secondary, onPressed: () => context.go('/member/plans')),
                        ],
                      ],
                    ),
    );
  }
}

class _PlanHero extends StatelessWidget {
  final Plan plan;
  const _PlanHero({required this.plan});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: .25), blurRadius: 28, offset: const Offset(0, 16))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(999)),
                child: const Text('MEMBERSHIP PLAN', style: TextStyle(color: AppColors.lime, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
              ),
              const Spacer(),
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: AppColors.lime.withValues(alpha: .18), borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.workspace_premium_rounded, color: AppColors.lime),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(plan.name, style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
          const SizedBox(height: 10),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(Formatters.money(plan.price, plan.currency), style: const TextStyle(color: AppColors.lime, fontSize: 34, fontWeight: FontWeight.w800)),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('/ ${plan.durationDays} days', style: TextStyle(color: Colors.white.withValues(alpha: .72), fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ]),
          const SizedBox(height: 14),
          Text(
            plan.description.isNotEmpty ? plan.description : 'A focused plan designed to keep you consistent and progressing.',
            style: TextStyle(color: Colors.white.withValues(alpha: .78), height: 1.6),
          ),
        ],
      ),
    );
  }
}
