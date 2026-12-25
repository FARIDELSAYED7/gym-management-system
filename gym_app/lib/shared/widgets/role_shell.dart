import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import 'decor/ui_settings.dart';

class NavItem {
  final String label;
  final IconData icon;
  final String route;
  const NavItem(this.label, this.icon, this.route);
}

class RoleShell extends StatelessWidget {
  final String title;
  final Widget body;
  final List<NavItem> items;
  final String currentRoute;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? header;
  final bool showBackButton;
  final String? backFallbackRoute;
  const RoleShell({
    super.key,
    required this.title,
    required this.body,
    required this.items,
    required this.currentRoute,
    this.actions,
    this.floatingActionButton,
    this.header,
    this.showBackButton = false,
    this.backFallbackRoute,
  });

  @override
  Widget build(BuildContext context) {
    final idx = items.indexWhere((i) => currentRoute == i.route || currentRoute.startsWith(i.route));
    final current = idx < 0 ? 0 : idx;
    final isSubPage = idx < 0 || showBackButton;
    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(title),
        leading: isSubPage
            ? Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 0, 8),
                child: GestureDetector(
                  onTap: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(backFallbackRoute ?? items.first.route);
                    }
                  },
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [BoxShadow(color: AppColors.primaryDark.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: const Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.text),
                  ),
                ),
              )
            : null,
        actions: [
          IconButton(
            tooltip: 'Display options',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => _showOptions(context),
          ),
          if (actions != null) ...actions!,
          const SizedBox(width: 6),
        ],
        backgroundColor: AppColors.background.withValues(alpha: 0.86),
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.only(bottom: 92),
        child: header == null
            ? body
            : Column(
                children: [
                  header!,
                  Expanded(child: body),
                ],
              ),
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xF2162A22),
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(color: AppColors.primaryDark.withValues(alpha: 0.28), blurRadius: 30, offset: const Offset(0, 14)),
              ],
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var i = 0; i < items.length; i++)
                  _NavPill(
                    item: items[i],
                    selected: i == current,
                    onTap: () => context.go(items[i].route),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavPill extends StatelessWidget {
  final NavItem item;
  final bool selected;
  final VoidCallback onTap;
  const _NavPill({required this.item, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.lime : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.icon, size: 22, color: selected ? AppColors.primaryDark : Colors.white.withValues(alpha: 0.72)),
              const SizedBox(height: 4),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.primaryDark : Colors.white.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showOptions(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (c) => Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(99)))),
        const SizedBox(height: 16),
        Text('Display options', style: Theme.of(c).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text('Personalize how the app looks and moves.', style: Theme.of(c).textTheme.bodySmall),
        const SizedBox(height: 12),
        Consumer<UiSettings>(builder: (context, settings, _) => Column(children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.auto_awesome_rounded, color: AppColors.primary),
            title: const Text('Ambient 3D background'),
            subtitle: const Text('Glow orbs and grid depth effects'),
            value: settings.ambientEffects,
            onChanged: (_) => settings.toggleAmbient(),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.motion_photos_on_rounded, color: AppColors.primary),
            title: const Text('Entrance animations'),
            subtitle: const Text('Staggered reveal on screens'),
            value: settings.animations,
            onChanged: (_) => settings.toggleAnimations(),
          ),
        ])),
      ]),
    ),
  );
}
