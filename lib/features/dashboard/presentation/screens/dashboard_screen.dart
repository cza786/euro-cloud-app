import 'package:eurocloud/core/l10n/app_localizations.dart';
import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/floating_bottom_dock.dart';
import 'package:eurocloud/core/widgets/motion_widgets.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/dashboard/data/quick_link_model.dart';
import 'package:eurocloud/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:eurocloud/features/dashboard/presentation/providers/quick_links_provider.dart';
import 'package:eurocloud/features/dashboard/presentation/widgets/hero_vault_carousel.dart';
import 'package:eurocloud/features/dashboard/presentation/widgets/recent_tx_feed.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Main Treasury Dashboard redesigned in the Electric Violet & Crisp Alabaster UI.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static const List<List<CashflowBarPoint>> _vaultCashflows = [
    [
      CashflowBarPoint(
        label: 'Jan',
        inflowNormalized: 0.78,
        outflowNormalized: 0.42,
        inflowLabel: r'$3.4k',
        outflowLabel: r'$1.8k',
      ),
      CashflowBarPoint(
        label: 'Feb',
        inflowNormalized: 0.68,
        outflowNormalized: 0.72,
        inflowLabel: r'$2.9k',
        outflowLabel: r'$3.1k',
      ),
      CashflowBarPoint(
        label: 'Mar',
        inflowNormalized: 0.44,
        outflowNormalized: 0.46,
        inflowLabel: r'$1.9k',
        outflowLabel: r'$2.0k',
      ),
      CashflowBarPoint(
        label: 'Apr',
        inflowNormalized: 0.80,
        outflowNormalized: 0.44,
        inflowLabel: r'$3.6k',
        outflowLabel: r'$1.9k',
      ),
      CashflowBarPoint(
        label: 'May',
        inflowNormalized: 0.64,
        outflowNormalized: 0.48,
        inflowLabel: r'$2.8k',
        outflowLabel: r'$2.1k',
      ),
    ],
    [
      CashflowBarPoint(
        label: 'Jan',
        inflowNormalized: 0.58,
        outflowNormalized: 0.34,
        inflowLabel: '£S 2.5M',
        outflowLabel: '£S 1.4M',
      ),
      CashflowBarPoint(
        label: 'Feb',
        inflowNormalized: 0.74,
        outflowNormalized: 0.52,
        inflowLabel: '£S 3.2M',
        outflowLabel: '£S 2.2M',
      ),
      CashflowBarPoint(
        label: 'Mar',
        inflowNormalized: 0.62,
        outflowNormalized: 0.40,
        inflowLabel: '£S 2.7M',
        outflowLabel: '£S 1.7M',
      ),
      CashflowBarPoint(
        label: 'Apr',
        inflowNormalized: 0.82,
        outflowNormalized: 0.38,
        inflowLabel: '£S 3.6M',
        outflowLabel: '£S 1.6M',
      ),
      CashflowBarPoint(
        label: 'May',
        inflowNormalized: 0.70,
        outflowNormalized: 0.46,
        inflowLabel: '£S 3.0M',
        outflowLabel: '£S 2.0M',
      ),
    ],
    [
      CashflowBarPoint(
        label: 'Jan',
        inflowNormalized: 0.52,
        outflowNormalized: 0.64,
        inflowLabel: '₺2.1k',
        outflowLabel: '₺2.7k',
      ),
      CashflowBarPoint(
        label: 'Feb',
        inflowNormalized: 0.66,
        outflowNormalized: 0.50,
        inflowLabel: '₺2.8k',
        outflowLabel: '₺2.1k',
      ),
      CashflowBarPoint(
        label: 'Mar',
        inflowNormalized: 0.48,
        outflowNormalized: 0.58,
        inflowLabel: '₺2.0k',
        outflowLabel: '₺2.4k',
      ),
      CashflowBarPoint(
        label: 'Apr',
        inflowNormalized: 0.72,
        outflowNormalized: 0.42,
        inflowLabel: '₺3.1k',
        outflowLabel: '₺1.8k',
      ),
      CashflowBarPoint(
        label: 'May',
        inflowNormalized: 0.60,
        outflowNormalized: 0.54,
        inflowLabel: '₺2.5k',
        outflowLabel: '₺2.3k',
      ),
    ],
    [
      CashflowBarPoint(
        label: 'Jan',
        inflowNormalized: 0.70,
        outflowNormalized: 0.36,
        inflowLabel: '€3.0k',
        outflowLabel: '€1.5k',
      ),
      CashflowBarPoint(
        label: 'Feb',
        inflowNormalized: 0.76,
        outflowNormalized: 0.48,
        inflowLabel: '€3.3k',
        outflowLabel: '€2.1k',
      ),
      CashflowBarPoint(
        label: 'Mar',
        inflowNormalized: 0.56,
        outflowNormalized: 0.34,
        inflowLabel: '€2.4k',
        outflowLabel: '€1.4k',
      ),
      CashflowBarPoint(
        label: 'Apr',
        inflowNormalized: 0.84,
        outflowNormalized: 0.40,
        inflowLabel: '€3.7k',
        outflowLabel: '€1.7k',
      ),
      CashflowBarPoint(
        label: 'May',
        inflowNormalized: 0.72,
        outflowNormalized: 0.38,
        inflowLabel: '€3.1k',
        outflowLabel: '€1.6k',
      ),
    ],
  ];

  void _openBranchPicker(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final activeBranch = ref.read(activeAccountProvider).activeBranchLabel;
    const branches = [
      'Aleppo HQ • USD',
      'Istanbul Desk • TRY',
      'Damascus Hub • SYP',
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.card),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'ACTIVE DESK',
                  style: textTheme.labelSmall?.copyWith(color: colors.primary),
                ),
                const SizedBox(height: AppSpacing.micro),
                Text('Branch & Valuation', style: textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Select the active treasury branch and reporting currency.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ...branches.map((branch) {
                  final selected = branch == activeBranch;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: InkWell(
                      onTap: () {
                        ref
                            .read(activeAccountProvider.notifier)
                            .setBranchLabel(branch);
                        Navigator.of(sheetContext).pop();
                      },
                      borderRadius: AppRadii.inputRadius,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? colors.primaryTint
                              : colors.surfaceCard,
                          borderRadius: AppRadii.inputRadius,
                          border: Border.all(
                            color: selected ? colors.primary : colors.outline,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(branch, style: textTheme.labelLarge),
                            if (selected)
                              Text(
                                'Active',
                                style: textTheme.labelSmall?.copyWith(
                                  color: colors.primary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openQuickActionSheet(
    BuildContext context, {
    required String title,
    required String description,
    required String routePath,
  }) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.card),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'TREASURY ALERT',
                  style: textTheme.labelSmall?.copyWith(color: colors.primary),
                ),
                const SizedBox(height: AppSpacing.micro),
                Text(title, style: textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  description,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    context.push(routePath);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Proceed'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final accountState = ref.watch(activeAccountProvider);
    final dashboard = ref.watch(dashboardProvider);
    final pinnedShortcuts = ref.watch(quickLinksProvider).pinned;

    final activeVault = dashboard.vaults[dashboard.activeVaultIndex];
    final firstName = accountState.profile.fullName.split(' ').first;
    final chartPoints =
        _vaultCashflows[dashboard.activeVaultIndex % _vaultCashflows.length];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          AppSpacing.xs,
          AppSpacing.pageMargin,
          AppSpacing.floatingDockClearance,
        ),
        children: [
          // Top Greeting & Action Bar (matching reference Screen 1 header)
          StaggeredEntrance(
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => context.push('/profile'),
                    borderRadius: AppRadii.pillRadius,
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.electricViolet,
                                AppColors.softLilac,
                              ],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.electricViolet.withValues(
                                  alpha: 0.22,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            accountState.profile.initials,
                            style: textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hello, $firstName',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              InkWell(
                                onTap: () => _openBranchPicker(context, ref),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircleAvatar(
                                      radius: 3.5,
                                      backgroundColor: colors.positive,
                                    ),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        accountState.activeBranchLabel,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodySmall?.copyWith(
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      LucideIcons.chevronDown,
                                      size: 13,
                                      color: colors.onSurfaceMuted,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.navMenu,
                  onPressed: () => MainShellScaffold.openDrawer(context),
                  icon: Icon(
                    LucideIcons.scanLine,
                    size: 21,
                    color: colors.onSurface,
                  ),
                ),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      tooltip: 'Pending Approvals (2)',
                      onPressed: () => _openQuickActionSheet(
                        context,
                        title: 'Pending Approvals (2)',
                        description:
                            '2 outgoing remittance batches await executive sign-off.',
                        routePath: '/remittance/monitor',
                      ),
                      icon: Icon(
                        LucideIcons.bell,
                        size: 21,
                        color: colors.onSurface,
                      ),
                    ),
                    Positioned(
                      top: 11,
                      right: 11,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.surface, width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),

          // Hero Liquidity Split Balance (Screen 1 Balance + Mint Delta Pill)
          StaggeredEntrance(
            index: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.availableLiquidity} • ${activeVault.currencyCode}',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                SplitBalanceDisplay(
                  formattedBalance: activeVault.formattedBalance,
                  deltaText: activeVault.deltaBadge,
                  isPositive: activeVault.isPositive,
                  fontSize: 28,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),

          // Selected Cash Fund Vault Switcher (Screen 2 My Cards inspiration)
          StaggeredEntrance(
            index: 2,
            child: HeroVaultCarousel(
              vaults: dashboard.vaults,
              activeIndex: dashboard.activeVaultIndex,
              onPageChanged: (index) =>
                  ref.read(dashboardProvider.notifier).setActiveVault(index),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),

          // Quick Actions 2-Column Bento (Screen 2 Most Spending 2-col inspiration)
          StaggeredEntrance(
            index: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        l10n.quickActions,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => context.push('/dashboard/customize'),
                      style: TextButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(LucideIcons.slidersHorizontal, size: 15),
                      label: Text(l10n.customize),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                GridView.builder(
                  itemCount: pinnedShortcuts.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.xs,
                    crossAxisSpacing: AppSpacing.sm,
                    mainAxisExtent: 86,
                  ),
                  itemBuilder: (context, index) {
                    final item = pinnedShortcuts[index];
                    return _QuickActionTile(
                      item: item,
                      onTap: () => context.push(item.routePath),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Recent Transactions Feed
          StaggeredEntrance(
            index: 4,
            child: RecentTxFeed(
              transactions: dashboard.transactions,
              onSeeAll: () => context.push('/dashboard/transactions'),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Mirrored Inflow / Outflow Chart Card (Screen 1 Chart)
          StaggeredEntrance(
            index: 5,
            child: AlabasterCard(
              child: MirroredCashflowChart(
                points: chartPoints,
                height: 156,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Active Treasury Desks Row (Screen 1 Pay by groups circular clusters inspiration)
          StaggeredEntrance(
            index: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Treasury Desks',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go('/centers'),
                      child: const Text('All Centers →'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                SizedBox(
                  height: 126,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _DeskCircleCard(
                        title: 'Aleppo HQ',
                        subtitle: 'USD Primary',
                        badges: const ['🇺🇸', '🇸🇾'],
                        onTap: () => ref
                            .read(activeAccountProvider.notifier)
                            .setBranchLabel('Aleppo HQ • USD'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _DeskCircleCard(
                        title: 'Istanbul Desk',
                        subtitle: 'TRY Clearing',
                        badges: const ['🇹🇷', '🇪🇺'],
                        onTap: () => ref
                            .read(activeAccountProvider.notifier)
                            .setBranchLabel('Istanbul Desk • TRY'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _DeskCircleCard(
                        title: 'Damascus Hub',
                        subtitle: 'SYP Reserve',
                        badges: const ['🇸🇾', '🇦🇪'],
                        onTap: () => ref
                            .read(activeAccountProvider.notifier)
                            .setBranchLabel('Damascus Hub • SYP'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _DeskCircleCard(
                        title: 'Agents Desk',
                        subtitle: '5 Corridors',
                        badges: const ['💶', '₮'],
                        onTap: () => context.push('/agents/transactions'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Vibrant Electric Violet Wave CTA Banner (Screen 2 bottom purple banner)
          StaggeredEntrance(
            index: 7,
            child: VioletWaveBanner(
              title: 'Live FX bulletin &\ntreasury reports',
              subtitle: 'Real-time spreads across USD, SYP, TRY & EUR',
              ctaLabel: 'Open FX Rates',
              onTap: () => context.go('/exchange'),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.item, required this.onTap});

  final QuickLinkShortcut item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final (bg, fg) = item.resolveColors(colors);

    return AlabasterCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 10,
      ),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: bg,
              shape: BoxShape.circle,
            ),
            child: Icon(item.icon, size: 15, color: fg),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                item.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeskCircleCard extends StatelessWidget {
  const _DeskCircleCard({
    required this.title,
    required this.subtitle,
    required this.badges,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final List<String> badges;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return SpringTapScale(
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.cardRadius,
        child: SizedBox(
          width: 96,
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: colors.surfaceCard,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.outline),
                  boxShadow: [
                    BoxShadow(
                      color: colors.cardShadow,
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(
                  child: SizedBox(
                    width: 44,
                    height: 28,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 0,
                          child: CircleAvatar(
                            radius: 13,
                            backgroundColor: colors.primaryTint,
                            child: Text(
                              badges.first,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                        if (badges.length > 1)
                          Positioned(
                            right: 0,
                            child: CircleAvatar(
                              radius: 13,
                              backgroundColor: colors.surfaceInput,
                              child: Text(
                                badges[1],
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
