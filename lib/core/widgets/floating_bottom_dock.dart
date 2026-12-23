import 'package:eurocloud/core/l10n/app_localizations.dart';
import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/features/dashboard/presentation/widgets/app_drawer.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Root shell providing the AppDrawer and crisp white bottom navigation dock.
class MainShellScaffold extends StatefulWidget {
  const MainShellScaffold({
    required this.currentLocation,
    required this.child,
    super.key,
  });

  final String currentLocation;
  final Widget child;

  static void openDrawer(BuildContext context) {
    final state = context.findAncestorStateOfType<_MainShellScaffoldState>();
    state?.openExecutiveDrawer();
  }

  @override
  State<MainShellScaffold> createState() => _MainShellScaffoldState();
}

class _MainShellScaffoldState extends State<MainShellScaffold> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void openExecutiveDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const AppDrawer(),
      body: Stack(
        children: [
          Positioned.fill(child: widget.child),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingBottomDock(
              currentLocation: widget.currentLocation,
              onMenuPressed: openExecutiveDrawer,
            ),
          ),
        ],
      ),
    );
  }
}

/// 5-slot crisp white bottom dock with Electric Violet active circle and bottom indicator bar.
class FloatingBottomDock extends StatelessWidget {
  const FloatingBottomDock({
    required this.currentLocation,
    required this.onMenuPressed,
    super.key,
  });

  final String currentLocation;
  final VoidCallback onMenuPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        border: Border(top: BorderSide(color: colors.outline)),
        boxShadow: [
          BoxShadow(
            color: colors.cardShadow,
            blurRadius: 28,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.sm,
            bottomPadding > 0 ? 4 : AppSpacing.xs,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Row(
                children: [
                  Expanded(
                    child: _DockItem(
                      icon: LucideIcons.layoutGrid,
                      label: l10n.navMenu,
                      isActive: false,
                      onTap: onMenuPressed,
                    ),
                  ),
                  Expanded(
                    child: _DockItem(
                      icon: LucideIcons.landmark,
                      label: l10n.navCenters,
                      isActive: currentLocation == '/centers',
                      onTap: () => context.go('/centers'),
                    ),
                  ),
                  Expanded(
                    child: _DockItem(
                      icon: LucideIcons.house,
                      label: l10n.navHome,
                      isActive: currentLocation == '/home',
                      onTap: () => context.go('/home'),
                    ),
                  ),
                  Expanded(
                    child: _DockItem(
                      icon: LucideIcons.wallet,
                      label: l10n.navWallets,
                      isActive: currentLocation == '/wallets',
                      onTap: () => context.go('/wallets'),
                    ),
                  ),
                  Expanded(
                    child: _DockItem(
                      icon: LucideIcons.arrowLeftRight,
                      label: l10n.navExchange,
                      isActive: currentLocation == '/exchange',
                      onTap: () => context.go('/exchange'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.inputRadius,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: MotionTokens.spring,
              curve: MotionTokens.easeOutExpo,
              width: isActive ? 40 : 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: isActive
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.electricViolet,
                          AppColors.royalViolet,
                        ],
                      )
                    : null,
                color: isActive ? null : Colors.transparent,
                borderRadius: AppRadii.pillRadius,
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: AppColors.electricViolet.withValues(
                            alpha: 0.30,
                          ),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                icon,
                size: 19,
                color: isActive ? Colors.white : colors.onSurfaceMuted,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? colors.onSurface : colors.onSurfaceMuted,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: MotionTokens.spring,
              curve: MotionTokens.easeOutExpo,
              width: isActive ? 24 : 0,
              height: 2.5,
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: AppRadii.pillRadius,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
