import 'package:eurocloud/core/l10n/app_localizations.dart';
import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class _DrawerItem {
  const _DrawerItem(this.title, this.routePath);
  final String title;
  final String routePath;
}

class _DrawerGroup {
  const _DrawerGroup({
    required this.id,
    required this.title,
    required this.icon,
    required this.items,
    this.initiallyExpanded = false,
  });

  final String id;
  final String title;
  final IconData icon;
  final List<_DrawerItem> items;
  final bool initiallyExpanded;
}

const List<_DrawerGroup> _kDrawerGroups = [
  _DrawerGroup(
    id: 'coa',
    title: 'Chart Of Accounts',
    icon: LucideIcons.bookOpen,
    items: [
      _DrawerItem('GL Tree Structure', '/coa/tree'),
      _DrawerItem('Add Account Wizard', '/coa/add'),
      _DrawerItem('Currency Ledgers', '/organization/currencies'),
    ],
  ),
  _DrawerGroup(
    id: 'acc-ops',
    title: 'Accounting Operations',
    icon: LucideIcons.fileSpreadsheet,
    items: [
      _DrawerItem('Adjustment', '/accounting/adjustments'),
      _DrawerItem('Receipt Voucher', '/accounting/receipt-voucher'),
      _DrawerItem('Payment Voucher', '/accounting/payment-voucher'),
      _DrawerItem('Daily Voucher', '/accounting/daily-voucher'),
    ],
  ),
  _DrawerGroup(
    id: 'acc-rep',
    title: 'Accounting Reports',
    icon: LucideIcons.chartBar,
    items: [
      _DrawerItem('Ledger Account', '/reports/ledger'),
      _DrawerItem('Trial Balance', '/reports/trial-balance'),
      _DrawerItem('Journal', '/reports/journal'),
      _DrawerItem('Cash Funds', '/reports/cash-funds'),
      _DrawerItem('Income Statement', '/reports/income-statement'),
      _DrawerItem('General Balance Sheet', '/reports/balance-sheet'),
    ],
  ),
  _DrawerGroup(
    id: 'ana-rep',
    title: 'Analytical Reports',
    icon: LucideIcons.chartPie,
    items: [
      _DrawerItem('Debtors Analysis', '/reports/debtors-analysis'),
      _DrawerItem('Cutting Valuation', '/fx/cutting-valuation'),
    ],
  ),
  _DrawerGroup(
    id: 'remit-ops',
    title: 'Remittance Operations',
    icon: LucideIcons.send,
    initiallyExpanded: true,
    items: [
      _DrawerItem('Receipt Remittance', '/remittance/send'),
      _DrawerItem('Remittance Payment', '/remittance/payout-queue'),
      _DrawerItem('Incoming', '/remittance/incoming'),
      _DrawerItem('Outgoing', '/remittance/outgoing'),
      _DrawerItem('Remittance Deposit', '/remittance/deposit'),
      _DrawerItem('Remittance Approval', '/remittance/monitor'),
    ],
  ),
  _DrawerGroup(
    id: 'agents',
    title: 'Agents',
    icon: LucideIcons.users,
    items: [_DrawerItem('Agent Transactions', '/agents/transactions')],
  ),
  _DrawerGroup(
    id: 'payments',
    title: 'Payments & Transfers',
    icon: LucideIcons.qrCode,
    items: [
      _DrawerItem('QR Code Payments', '/payments/qr'),
      _DrawerItem('IBAN & Bank Transfer', '/payments/iban'),
    ],
  ),
  _DrawerGroup(
    id: 'bulletin',
    title: 'FX & Precious Metals',
    icon: LucideIcons.arrowLeftRight,
    items: [
      _DrawerItem('Live FX & Gold Board', '/exchange'),
      _DrawerItem('Buy / Sell Currencies & Metals', '/fx/trade'),
      _DrawerItem('Public Announcements', '/public/posts'),
    ],
  ),
  _DrawerGroup(
    id: 'org-settings',
    title: 'Organization Settings',
    icon: LucideIcons.building2,
    items: [
      _DrawerItem('Currency Asset Manager', '/organization/currencies'),
      _DrawerItem('Add Currency', '/organization/add-currency'),
      _DrawerItem('Customize Shortcuts', '/dashboard/customize'),
    ],
  ),
  _DrawerGroup(
    id: 'centers',
    title: 'Centers',
    icon: LucideIcons.landmark,
    items: [_DrawerItem('Centers Directory', '/centers')],
  ),
  _DrawerGroup(
    id: 'settings',
    title: 'Settings',
    icon: LucideIcons.settings,
    items: [
      _DrawerItem('App Settings Hub', '/organization/settings'),
      _DrawerItem('PIN & Biometrics', '/organization/security'),
      _DrawerItem('KYC Compliance', '/organization/kyc'),
    ],
  ),
];

/// Floating slide-out executive navigation sheet in Crisp Alabaster & Electric Violet.
class AppDrawer extends ConsumerStatefulWidget {
  const AppDrawer({super.key});

  @override
  ConsumerState<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends ConsumerState<AppDrawer> {
  late final Set<String> _expanded = {
    for (final g in _kDrawerGroups)
      if (g.initiallyExpanded) g.id,
  };

  void _toggle(String id) {
    setState(() {
      if (_expanded.contains(id)) {
        _expanded.remove(id);
      } else {
        _expanded.add(id);
      }
    });
  }

  void _navigate(String routePath) {
    Navigator.of(context).pop();
    if (routePath == '/centers' ||
        routePath == '/home' ||
        routePath == '/wallets' ||
        routePath == '/exchange') {
      context.go(routePath);
    } else {
      context.push(routePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final accountState = ref.watch(activeAccountProvider);
    final profile = accountState.profile;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      width: 328,
      child: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: colors.surfaceCard.withValues(alpha: 0.98),
            borderRadius: AppRadii.cardRadius,
            border: Border.all(color: colors.outline),
            boxShadow: [
              BoxShadow(
                color: colors.cardShadow,
                blurRadius: 40,
                offset: const Offset(12, 0),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: AppRadii.cardRadius,
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: colors.outline)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.electricViolet,
                                      AppColors.royalViolet,
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  profile.initials,
                                  style: textTheme.headlineMedium?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: InkWell(
                                  onTap: () => _navigate('/profile'),
                                  borderRadius: AppRadii.pillRadius,
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: colors.surfaceCard,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: colors.outline),
                                    ),
                                    child: Icon(
                                      LucideIcons.pencil,
                                      size: 13,
                                      color: colors.onSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          InkWell(
                            onTap: () => ref
                                .read(activeAccountProvider.notifier)
                                .toggleLightDark(),
                            borderRadius: AppRadii.pillRadius,
                            child: Container(
                              height: AppSpacing.minTapTarget,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceInput,
                                borderRadius: AppRadii.pillRadius,
                                border: Border.all(color: colors.outline),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _ThemeModeDot(
                                    icon: LucideIcons.sun,
                                    active: !isDark,
                                  ),
                                  const SizedBox(width: 4),
                                  _ThemeModeDot(
                                    icon: LucideIcons.moon,
                                    active: isDark,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              profile.fullName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.micro,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primaryTint,
                              borderRadius: AppRadii.pillRadius,
                            ),
                            child: Text(
                              profile.roleLabel,
                              style: textTheme.labelSmall?.copyWith(
                                color: colors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.micro),
                      Text(
                        profile.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),

                // Accordions
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    itemCount: _kDrawerGroups.length,
                    itemBuilder: (context, index) {
                      final group = _kDrawerGroups[index];
                      final isOpen = _expanded.contains(group.id);
                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.micro,
                        ),
                        child: Column(
                          children: [
                            InkWell(
                              onTap: () => _toggle(group.id),
                              borderRadius: AppRadii.inputRadius,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: AppSpacing.minTapTarget,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          color: isOpen
                                              ? colors.primaryTint
                                              : colors.surfaceInput,
                                          borderRadius: AppRadii.smRadius,
                                        ),
                                        child: Icon(
                                          group.icon,
                                          size: 16,
                                          color: isOpen
                                              ? colors.primary
                                              : colors.onSurfaceMuted,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: Text(
                                          group.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.labelLarge,
                                        ),
                                      ),
                                      AnimatedRotation(
                                        turns: isOpen ? 0.5 : 0,
                                        duration: MotionTokens.drawerAccordion,
                                        curve: MotionTokens.easeOutExpo,
                                        child: Icon(
                                          LucideIcons.chevronDown,
                                          size: 16,
                                          color: colors.onSurfaceMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            AnimatedCrossFade(
                              firstChild: const SizedBox.shrink(),
                              secondChild: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: AppSpacing.xl,
                                  end: AppSpacing.xs,
                                  bottom: AppSpacing.xs,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: group.items.map((item) {
                                    return InkWell(
                                      onTap: () => _navigate(item.routePath),
                                      borderRadius: AppRadii.smRadius,
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          minHeight: 40,
                                        ),
                                        child: Align(
                                          alignment:
                                              AlignmentDirectional.centerStart,
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.sm,
                                            ),
                                            child: Text(
                                              item.title,
                                              style: textTheme.bodyMedium
                                                  ?.copyWith(
                                                    color:
                                                        colors.onSurfaceMuted,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                              crossFadeState: isOpen
                                  ? CrossFadeState.showSecond
                                  : CrossFadeState.showFirst,
                              duration: MotionTokens.drawerAccordion,
                              sizeCurve: MotionTokens.easeOutExpo,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Footer
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: colors.outline)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '${accountState.activeBranchLabel.split('•').first.trim()} • v4.2',
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall,
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          ref
                              .read(activeAccountProvider.notifier)
                              .lockSession();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.negative,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 44),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(LucideIcons.logOut, size: 16),
                        label: Text(l10n.lockSession),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeModeDot extends StatelessWidget {
  const _ThemeModeDot({required this.icon, required this.active});

  final IconData icon;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: active ? colors.surfaceCard : Colors.transparent,
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        size: 14,
        color: active ? colors.primary : colors.onSurfaceMuted,
      ),
    );
  }
}
