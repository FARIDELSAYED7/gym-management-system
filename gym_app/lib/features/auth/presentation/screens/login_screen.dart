import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/decor/animated_reveal.dart';
import '../../../../shared/widgets/decor/scene_background.dart';
import '../viewmodels/auth_viewmodel.dart';

class LoginScreen extends StatefulWidget {
  final bool staffMode;
  const LoginScreen({super.key, this.staffMode = false});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final vm = context.read<AuthViewModel>();
    final ok = await vm.signIn(_email.text, _password.text);
    if (!mounted) return;
    if (!ok) {
      final msg = vm.error ?? 'Sign in failed.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    final loading = vm.status == AuthStatus.loading;
    return Scaffold(
      body: SceneBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedReveal(
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => context.go('/splash'),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .8),
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.primaryDark),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const _BrandMark(compact: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 80),
                      child: Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: Colors.white),
                          boxShadow: [
                            BoxShadow(color: AppColors.primaryDark.withValues(alpha: 0.08), blurRadius: 40, offset: const Offset(0, 20)),
                          ],
                        ),
                        child: Form(
                          key: _form,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  gradient: AppColors.heroGradient,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Icon(widget.staffMode ? Icons.admin_panel_settings_outlined : Icons.fitness_center_rounded, color: AppColors.lime, size: 28),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                widget.staffMode ? 'Staff sign in' : 'Welcome back',
                                style: Theme.of(context).textTheme.displaySmall,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.staffMode
                                    ? 'Sign in with your staff account to manage the club.'
                                    : 'Sign in to manage your training, plans, and sessions.',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary, height: 1.6),
                              ),
                              const SizedBox(height: 28),
                              AppTextField(
                                label: 'Email',
                                hint: 'name@example.com',
                                controller: _email,
                                validator: Validators.email,
                                keyboardType: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                label: 'Password',
                                hint: 'Enter your password',
                                controller: _password,
                                validator: (v) => Validators.requiredField(v, 'Password'),
                                obscure: _obscure,
                                suffixIcon: IconButton(
                                  icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                                  onPressed: () => setState(() => _obscure = !_obscure),
                                ),
                              ),
                              const SizedBox(height: 28),
                              AppButton(label: 'Sign in', loading: loading, onPressed: loading ? null : _submit, icon: Icons.arrow_forward_rounded),
                              const SizedBox(height: 14),
                              if (!widget.staffMode) ...[
                                AppButton(label: 'Create account', variant: AppButtonVariant.secondary, onPressed: () => context.go('/register')),
                                const SizedBox(height: 8),
                                TextButton(onPressed: () => context.go('/staff-login'), child: const Text('Staff sign in')),
                              ] else ...[
                                TextButton(onPressed: () => context.go('/login'), child: const Text('Back to member sign in')),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    AnimatedReveal(
                      delay: const Duration(milliseconds: 180),
                      child: Text(
                        'By continuing you agree to train hard and stay consistent.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  final bool compact;
  const _BrandMark({this.compact = false});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 40 : 48,
          height: compact ? 40 : 48,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: .25), blurRadius: 16, offset: const Offset(0, 8))],
          ),
          child: const Icon(Icons.bolt_rounded, color: AppColors.lime, size: 22),
        ),
        const SizedBox(width: 12),
        const Text('FORGE', style: TextStyle(color: AppColors.primaryDark, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 2.5)),
      ],
    );
  }
}
