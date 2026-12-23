import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/public_hub/data/center_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Centers Directory screen matching `centers_directory_alabaster`.
class CentersScreen extends ConsumerStatefulWidget {
  const CentersScreen({super.key});

  @override
  ConsumerState<CentersScreen> createState() => _CentersScreenState();
}

class _CentersScreenState extends ConsumerState<CentersScreen> {
  String _query = '';
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filtered = kMockCenters.where((c) {
      final matchesFilter = switch (_filter) {
        'online' => c.isOnline,
        'syria' => c.region == 'syria',
        'turkey' => c.region == 'turkey',
        _ => true,
      };
      if (!matchesFilter) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return c.name.toLowerCase().contains(q) ||
          c.arabicName.contains(_query) ||
          c.location.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q);
    }).toList();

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
          AlabasterPageHeader(
            title: 'Centers Directory',
            subtitle: '4 regional desks • Syria & Turkey',
            trailing: [
              AlabasterCircleButton(
                icon: isDark ? LucideIcons.sun : LucideIcons.moon,
                onTap: () =>
                    ref.read(activeAccountProvider.notifier).toggleLightDark(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Search pill
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Search branch, city, or phone',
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
          const SizedBox(height: AppSpacing.sm),

          // Horizontal Filter Chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _RegionChip(
                  label: 'All Branches',
                  active: _filter == 'all',
                  onTap: () => setState(() => _filter = 'all'),
                ),
                const SizedBox(width: AppSpacing.xs),
                _RegionChip(
                  label: 'Online Now',
                  active: _filter == 'online',
                  showOnlineDot: true,
                  onTap: () => setState(() => _filter = 'online'),
                ),
                const SizedBox(width: AppSpacing.xs),
                _RegionChip(
                  label: 'Syria',
                  active: _filter == 'syria',
                  onTap: () => setState(() => _filter = 'syria'),
                ),
                const SizedBox(width: AppSpacing.xs),
                _RegionChip(
                  label: 'Turkey',
                  active: _filter == 'turkey',
                  onTap: () => setState(() => _filter = 'turkey'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          if (filtered.isEmpty)
            AlabasterCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  Icon(
                    LucideIcons.mapPinOff,
                    size: 32,
                    color: colors.onSurfaceMuted,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text('No branches found', style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Try clearing your search or selecting All Branches.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            )
          else
            ...filtered.map((branch) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AlabasterCard(
                  accentLeftColor: branch.isOnline
                      ? AppColors.mintEmerald
                      : colors.outline,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(branch.name, style: textTheme.titleMedium),
                                const SizedBox(height: 2),
                                Directionality(
                                  textDirection: TextDirection.rtl,
                                  child: Text(
                                    branch.arabicName,
                                    style: AppTypography.arabicMd(
                                      color: colors.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatusBadge(
                            label: branch.isOnline ? 'Online' : 'After Hours',
                            tone: branch.isOnline
                                ? StatusBadgeTone.positive
                                : StatusBadgeTone.warning,
                            showPulseDot: branch.isOnline,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(branch.location, style: textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text(
                        branch.phone,
                        style: AppTypography.monoMd(color: colors.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          AlabasterCircleButton(
                            icon: LucideIcons.phone,
                            tooltip: 'Call ${branch.name}',
                            onTap: () => showAlabasterToast(
                              context,
                              'Calling ${branch.name}...',
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => showAlabasterToast(
                                context,
                                'Opening route to ${branch.name}',
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: colors.primary,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(48),
                                shape: const StadiumBorder(),
                              ),
                              icon: const Icon(
                                LucideIcons.mapPin,
                                size: 16,
                                color: Colors.white,
                              ),
                              label: const Text('Navigate'),
                            ),
                          ),
                        ],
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

class _RegionChip extends StatelessWidget {
  const _RegionChip({
    required this.label,
    required this.active,
    required this.onTap,
    this.showOnlineDot = false,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final bool showOnlineDot;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.pillRadius,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: active ? colors.primary : colors.surfaceCard,
          borderRadius: AppRadii.pillRadius,
          border: Border.all(
            color: active ? colors.primary : colors.outline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showOnlineDot) ...[
              const CircleAvatar(
                radius: 4,
                backgroundColor: AppColors.mintEmerald,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: textTheme.labelSmall?.copyWith(
                color: active ? Colors.white : colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
