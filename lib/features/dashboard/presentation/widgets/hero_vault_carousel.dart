import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/motion_widgets.dart';
import 'package:eurocloud/features/dashboard/data/cash_fund_model.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Selected Vault / Cash Funds card inspired by the reference My Cards switcher
/// with a matte carbon mini vault card and violet dot pagination.
class HeroVaultCarousel extends StatefulWidget {
  const HeroVaultCarousel({
    required this.vaults,
    required this.activeIndex,
    required this.onPageChanged,
    super.key,
  });

  final List<CashFundVault> vaults;
  final int activeIndex;
  final ValueChanged<int> onPageChanged;

  @override
  State<HeroVaultCarousel> createState() => _HeroVaultCarouselState();
}

class _HeroVaultCarouselState extends State<HeroVaultCarousel> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.activeIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AlabasterCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: "Cash Funds" + Active count + quick report & "+" violet circle
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cash Funds',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.vaults.length} Active Vaults',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => context.push('/reports/cash-funds'),
                borderRadius: AppRadii.pillRadius,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colors.surfaceInput,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    LucideIcons.search,
                    size: 18,
                    color: colors.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              InkWell(
                onTap: () => context.push('/organization/add-currency'),
                borderRadius: AppRadii.pillRadius,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.electricViolet,
                        AppColors.royalViolet,
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.electricViolet.withValues(alpha: 0.30),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    LucideIcons.plus,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Inner Selected Vault PageView
          SizedBox(
            height: 86,
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.vaults.length,
              onPageChanged: widget.onPageChanged,
              itemBuilder: (context, index) {
                final vault = widget.vaults[index];
                final isActive = index == widget.activeIndex;
                return AnimatedOpacity(
                  opacity: isActive ? 1.0 : 0.72,
                  duration: MotionTokens.spring,
                  child: _SelectedVaultInnerCard(vault: vault),
                );
              },
            ),
          ),
          const SizedBox(height: 6),

          // Violet dot indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.vaults.length, (index) {
              final active = index == widget.activeIndex;
              return GestureDetector(
                onTap: () => _controller.animateToPage(
                  index,
                  duration: MotionTokens.spring,
                  curve: MotionTokens.easeOutExpo,
                ),
                child: AnimatedContainer(
                  duration: MotionTokens.spring,
                  curve: MotionTokens.easeOutExpo,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 16 : 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: active ? colors.primary : colors.outline,
                    borderRadius: AppRadii.pillRadius,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _SelectedVaultInnerCard extends StatelessWidget {
  const _SelectedVaultInnerCard({required this.vault});

  final CashFundVault vault;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return SpringTapScale(
      onTap: () => context.push('/reports/cash-funds'),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadii.inputRadius,
          border: Border.all(color: colors.outline),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Selected Vault',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(fontSize: 11),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    vault.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            vault.formattedBalance,
                            style: AppTypography.monoMd(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: vault.isPositive
                                ? colors.positiveTint
                                : colors.negativeTint,
                            borderRadius: AppRadii.pillRadius,
                          ),
                          child: Text(
                            vault.deltaBadge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: vault.isPositive
                                  ? colors.positive
                                  : colors.negative,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),

            // Sleek Matte Carbon Mini Vault Card (matching reference right-side mini card)
            Container(
              width: 78,
              height: 54,
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.carbonElevated, AppColors.carbonDeep],
                ),
                borderRadius: AppRadii.smRadius,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.matteCarbon.withValues(alpha: 0.20),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        vault.flagEmoji,
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        vault.currencyCode,
                        style: textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: 72,
                    height: 18,
                    child: CustomPaint(
                      painter: _SparklinePainter(points: vault.sparklinePoints),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({required this.points});

  final List<double> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final path = Path();
    final stepX = size.width / (points.length - 1);

    for (var i = 0; i < points.length; i++) {
      final x = i * stepX;
      final y = size.height - (points[i].clamp(0.0, 1.0) * size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        final prevX = (i - 1) * stepX;
        final prevY =
            size.height - (points[i - 1].clamp(0.0, 1.0) * size.height);
        final ctrlX = (prevX + x) / 2;
        path.cubicTo(ctrlX, prevY, ctrlX, y, x, y);
      }
    }

    final strokePaint = Paint()
      ..color = AppColors.softLilac
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.points != points;
}
