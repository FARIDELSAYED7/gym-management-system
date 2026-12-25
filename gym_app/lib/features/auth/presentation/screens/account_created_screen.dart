import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/decor/animated_reveal.dart';
import '../../../../shared/widgets/decor/scene_background.dart';

class AccountCreatedScreen extends StatelessWidget {
  const AccountCreatedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SceneBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: () => context.go('/register'),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .8),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.primaryDark),
                    ),
                  ),
                ),
                const Spacer(),
                AnimatedReveal(
                  duration: const Duration(milliseconds: 700),
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.limeGradient,
                      boxShadow: [BoxShadow(color: AppColors.lime.withValues(alpha: .45), blurRadius: 40, offset: const Offset(0, 16))],
                    ),
                    child: const Icon(Icons.check_rounded, color: AppColors.primaryDark, size: 56),
                  ),
                ),
                const SizedBox(height: 32),
                AnimatedReveal(
                  delay: const Duration(milliseconds: 150),
                  child: Text('You\'re in.', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 40)),
                ),
                const SizedBox(height: 12),
                AnimatedReveal(
                  delay: const Duration(milliseconds: 260),
                  child: Text(
                    'Your member account is ready. Sign in and start building your strongest self.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary, height: 1.7),
                  ),
                ),
                const SizedBox(height: 28),
                AnimatedReveal(
                  delay: const Duration(milliseconds: 360),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: .08), borderRadius: BorderRadius.circular(14)),
                          child: const Icon(Icons.tips_and_updates_outlined, color: AppColors.primary),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(child: Text('Tip: complete your profile and pick a plan to unlock bookings.')),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                AnimatedReveal(
                  delay: const Duration(milliseconds: 460),
                  child: AppButton(label: 'Go to sign in', icon: Icons.arrow_forward_rounded, onPressed: () => context.go('/login')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
