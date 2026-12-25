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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final vm = context.read<AuthViewModel>();
    final err = await vm.register(fullName: _name.text, email: _email.text, phone: _phone.text, password: _password.text);
    if (!mounted) return;
    if (err == null) {
      context.go('/account-created');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthViewModel>().status == AuthStatus.loading;
    return Scaffold(
      body: SceneBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: AnimatedReveal(
                  delay: const Duration(milliseconds: 60),
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: Colors.white),
                      boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: 0.08), blurRadius: 40, offset: const Offset(0, 20))],
                    ),
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => context.go('/login'),
                                icon: const Icon(Icons.arrow_back_rounded),
                                style: IconButton.styleFrom(backgroundColor: AppColors.background),
                              ),
                              const SizedBox(width: 8),
                              Text('Create account', style: Theme.of(context).textTheme.titleLarge),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text('Start your journey', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 30)),
                          const SizedBox(height: 8),
                          Text('Register as a member to browse plans, book trainers, and track your sessions.',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary, height: 1.6)),
                          const SizedBox(height: 24),
                          AppTextField(label: 'Full name', hint: 'Your full name', controller: _name, validator: (v) => Validators.requiredField(v, 'Full name')),
                          const SizedBox(height: 16),
                          AppTextField(label: 'Email', hint: 'name@example.com', controller: _email, validator: Validators.email, keyboardType: TextInputType.emailAddress),
                          const SizedBox(height: 16),
                          AppTextField(label: 'Phone number', hint: '+20 ...', controller: _phone, validator: Validators.phone, keyboardType: TextInputType.phone),
                          const SizedBox(height: 16),
                          AppTextField(
                            label: 'Password',
                            hint: 'Create a strong password',
                            controller: _password,
                            validator: Validators.password,
                            obscure: _obscure,
                            suffixIcon: IconButton(
                              icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                          const SizedBox(height: 28),
                          AppButton(label: 'Create account', loading: loading, onPressed: loading ? null : _submit, icon: Icons.bolt_rounded),
                          const SizedBox(height: 12),
                          AppButton(label: 'Back to sign in', variant: AppButtonVariant.secondary, onPressed: () => context.go('/login')),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
