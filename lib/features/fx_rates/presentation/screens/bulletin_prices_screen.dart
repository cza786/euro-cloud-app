import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/core/widgets/tabular_amount_text.dart';
import 'package:eurocloud/core/widgets/three_step_wizard.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/fx_rates/data/rate_pair_model.dart';
import 'package:eurocloud/features/fx_rates/presentation/screens/currency_metal_trade_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Exchange Bulletin Prices screen matching `exchange_bulletin_prices_alabaster`.
class BulletinPricesScreen extends ConsumerStatefulWidget {
  const BulletinPricesScreen({super.key, this.initialBranchMode = true});

  final bool initialBranchMode;

  @override
  ConsumerState<BulletinPricesScreen> createState() =>
      _BulletinPricesScreenState();
}

class _BulletinPricesScreenState extends ConsumerState<BulletinPricesScreen> {
  late bool _isBranchMode = widget.initialBranchMode;
  int _subTabIndex =
      1; // Public: 0=Favorites, 1=All | Branch: 0=EXCHANGE, 1=REMITTANCE
  String _search = '';
  late List<RatePair> _pairs = List.of(kMockRatePairs);

  @override
  void initState() {
    super.initState();
    _subTabIndex = _isBranchMode ? 0 : 1;
  }

  void _toggleFavorite(String pair) {
    setState(() {
      _pairs = _pairs
          .map(
            (p) => p.pair == pair ? p.copyWith(isFavorite: !p.isFavorite) : p,
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filtered = _pairs.where((p) {
      if (_isBranchMode) {
        if (_subTabIndex == 2 && !p.isMetal) return false;
      } else {
        if (_subTabIndex == 0 && !p.isFavorite) return false;
        if (_subTabIndex == 2 && !p.isMetal) return false;
      }
      if (_search.isEmpty) return true;
      return p.pair.toLowerCase().contains(_search.toLowerCase());
    }).toList();

    final isRemittanceRates = _isBranchMode && _subTabIndex == 1;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          AppSpacing.md,
          AppSpacing.pageMargin,
          AppSpacing.floatingDockClearance,
        ),
        children: [
          // Top Row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bulletin Prices',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 4,
                          backgroundColor: AppColors.mintEmerald,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Live Rates • Updated 1m ago',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              AlabasterCircleButton(
                icon: LucideIcons.coins,
                dark: true,
                tooltip: 'Trade FX & Metals',
                onTap: () => context.push('/fx/trade'),
              ),
              const SizedBox(width: AppSpacing.xs),
              AlabasterCircleButton(
                icon: isDark ? LucideIcons.sun : LucideIcons.moon,
                onTap: () =>
                    ref.read(activeAccountProvider.notifier).toggleLightDark(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SlidingPillTabs(
            tabs: const ['Public', 'Branch'],
            selectedIndex: _isBranchMode ? 1 : 0,
            onChanged: (idx) {
              setState(() {
                _isBranchMode = idx == 1;
                _subTabIndex = _isBranchMode ? 0 : 1;
              });
            },
          ),

          if (_isBranchMode) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                borderRadius: AppRadii.cardRadius,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.royalViolet,
                    AppColors.electricViolet,
                    AppColors.softLilac,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.electricViolet.withValues(alpha: 0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            'دلو شركة روهين',
                            style: AppTypography.arabicMd(color: Colors.white),
                          ),
                        ),
                        Text(
                          'Institutional Desk • Tier 1 Spread',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const StatusBadge(
                    label: 'Active',
                    tone: StatusBadgeTone.metal,
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.md),
          SlidingPillTabs(
            tabs: _isBranchMode
                ? const ['EXCHANGE', 'REMITTANCE', 'METALS']
                : const ['Favorites', 'All', 'Metals'],
            selectedIndex: _subTabIndex,
            darkThumb: _isBranchMode,
            onChanged: (idx) => setState(() => _subTabIndex = idx),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Search Pill
          TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: InputDecoration(
              hintText: 'Search pair (USD/TRY, USDT, AED)',
              prefixIcon: const Icon(LucideIcons.search, size: 18),
              border: OutlineInputBorder(
                borderRadius: AppRadii.pillRadius,
                borderSide: BorderSide(color: colors.outline),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadii.pillRadius,
                borderSide: BorderSide(color: colors.outline),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 4-Column Table Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Row(
              children: [
                Expanded(child: Text('PAIR', style: textTheme.labelSmall)),
                SizedBox(
                  width: 64,
                  child: Text(
                    'BUY',
                    textAlign: TextAlign.end,
                    style: textTheme.labelSmall,
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 64,
                  child: Text(
                    'SALE',
                    textAlign: TextAlign.end,
                    style: textTheme.labelSmall,
                  ),
                ),
                const SizedBox(width: 32),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),

          if (filtered.isEmpty)
            AlabasterCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  Icon(
                    LucideIcons.searchX,
                    size: 32,
                    color: colors.onSurfaceMuted,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text('No matching pairs', style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Try another currency code or switch tabs.',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            )
          else
            ...filtered.map((item) {
              final buy = isRemittanceRates ? item.remitBuy : item.exchangeBuy;
              final sale = isRemittanceRates
                  ? item.remitSale
                  : item.exchangeSale;
              final badgeTone = switch (item.trend) {
                1 => StatusBadgeTone.positive,
                -1 => StatusBadgeTone.negative,
                _ => StatusBadgeTone.neutral,
              };

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: AlabasterCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          CurrencyMetalTradeScreen(initialPair: item.pair),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 42,
                        height: 28,
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: colors.surfaceInput,
                              child: Text(
                                item.baseFlag,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            Positioned(
                              left: 14,
                              child: CircleAvatar(
                                radius: 12,
                                backgroundColor: colors.surfaceCard,
                                child: Text(
                                  item.quoteFlag,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.pair,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            StatusBadge(
                              label: item.changeBadge,
                              tone: badgeTone,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.micro),
                      SizedBox(
                        width: 64,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: TabularAmountText(
                            buy.toStringAsFixed(4),
                            textAlign: TextAlign.end,
                            style: AppTypography.monoMd(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 64,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: TabularAmountText(
                            sale.toStringAsFixed(4),
                            textAlign: TextAlign.end,
                            style: AppTypography.monoMd(color: colors.primary),
                          ),
                        ),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        onPressed: () => _toggleFavorite(item.pair),
                        icon: Icon(
                          LucideIcons.star,
                          size: 18,
                          color: item.isFavorite
                              ? colors.primary
                              : colors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
