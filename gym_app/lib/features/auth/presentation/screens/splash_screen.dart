import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/decor/animated_reveal.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _bg;
  late final AnimationController _float;

  static const _heroImage =
      'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&w=1200&q=80';
  static const _cardImage =
      'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?auto=format&fit=crop&w=800&q=80';

  @override
  void initState() {
    super.initState();
    _bg = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat(reverse: true);
    _float = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bg.dispose();
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: AnimatedBuilder(
        animation: Listenable.merge([_bg, _float]),
        builder: (context, _) {
          final t = _bg.value;
          final floatY = math.sin(_float.value * math.pi) * 10;
          return Stack(
            children: [
              // Animated gradient base
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(-0.8 + t * 0.4, -1),
                    end: Alignment(0.8, 1 - t * 0.3),
                    colors: const [Color(0xFF091511), Color(0xFF183D2E), Color(0xFF2B654F)],
                  ),
                ),
              ),
              // Hero image with fade
              Positioned(
                top: -40,
                left: -20,
                right: -20,
                height: size.height * 0.58,
                child: ShaderMask(
                  shaderCallback: (r) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black, Colors.black, Colors.transparent],
                    stops: [0.0, 0.55, 1.0],
                  ).createShader(r),
                  blendMode: BlendMode.dstIn,
                  child: Opacity(
                    opacity: 0.55,
                    child: Image.network(
                      _heroImage,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.2),
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
              // Decorative glow blobs
              Positioned(top: 80 + t * 30, right: -60, child: _blob(220, AppColors.lime.withValues(alpha: .28))),
              Positioned(bottom: 220 - t * 20, left: -70, child: _blob(200, const Color(0xFF6BE3A1).withValues(alpha: .18))),
              // Floating accent ring
              Positioned(
                top: size.height * 0.18 + floatY,
                right: 28,
                child: Transform.rotate(
                  angle: -0.25 + t * 0.1,
                  child: Container(
                    width: 120,
                    height: 74,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(60),
                      border: Border.all(color: AppColors.lime.withValues(alpha: .55), width: 1.5),
                    ),
                  ),
                ),
              ),
              // Content
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedReveal(
                        delay: const Duration(milliseconds: 100),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.lime,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [BoxShadow(color: AppColors.lime.withValues(alpha: .4), blurRadius: 20, offset: const Offset(0, 8))],
                              ),
                              child: const Icon(Icons.bolt_rounded, color: AppColors.primaryDark, size: 26),
                            ),
                            const SizedBox(width: 12),
                            const Text('FORGE', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 3)),
                          ],
                        ),
                      ),
                      const Spacer(),
                      // Floating 3D-style feature card
                      AnimatedReveal(
                        delay: const Duration(milliseconds: 250),
                        offset: const Offset(0, 30),
                        child: Transform.translate(
                          offset: Offset(0, -floatY * 0.6),
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.001)
                              ..rotateX(-0.06)
                              ..rotateY(0.06),
                            child: _HeroCard(imageUrl: _cardImage),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      AnimatedReveal(
                        delay: const Duration(milliseconds: 400),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                          ),
                          child: const Text('YOUR FITNESS, ELEVATED',
                              style: TextStyle(color: AppColors.lime, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.8)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      AnimatedReveal(
                        delay: const Duration(milliseconds: 520),
                        child: const Text(
                          'Train with\npurpose.',
                          style: TextStyle(color: Colors.white, fontSize: 46, fontWeight: FontWeight.w800, height: 1.05, letterSpacing: -1.5),
                        ),
                      ),
                      const SizedBox(height: 14),
                      AnimatedReveal(
                        delay: const Duration(milliseconds: 640),
                        child: Text(
                          'Memberships, elite trainers, and sessions — all in one powerful place.',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontSize: 15, height: 1.6),
                        ),
                      ),
                      const SizedBox(height: 28),
                      AnimatedReveal(
                        delay: const Duration(milliseconds: 760),
                        child: AppButton(
                          label: 'Get Started',
                          variant: AppButtonVariant.lime,
                          icon: Icons.arrow_forward_rounded,
                          onPressed: () => context.go('/login'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      AnimatedReveal(
                        delay: const Duration(milliseconds: 860),
                        child: Center(
                          child: TextButton(
                            onPressed: () => context.go('/register'),
                            child: Text('New here? Create a member account', style: TextStyle(color: Colors.white.withValues(alpha: 0.85))),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _blob(double size, Color color) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [color, Colors.transparent])),
        ),
      );
}

class _HeroCard extends StatelessWidget {
  final String imageUrl;
  const _HeroCard({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 40, offset: const Offset(0, 24)),
          BoxShadow(color: AppColors.lime.withValues(alpha: 0.18), blurRadius: 30, offset: const Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.primary,
                child: const Icon(Icons.fitness_center, color: Colors.white54, size: 56),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.65)],
                ),
              ),
            ),
            Positioned(
              left: 18,
              bottom: 16,
              right: 18,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(999)),
                    child: const Text('LIVE STRONG', style: TextStyle(color: AppColors.primaryDark, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
                  ),
                  const Spacer(),
                  _miniStat('500+', 'Members'),
                  const SizedBox(width: 16),
                  _miniStat('50+', 'Classes'),
                ],
              ),
            ),
            Positioned(
              top: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                ),
                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniStat(String value, String label) => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
          Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 10)),
        ],
      );
}
