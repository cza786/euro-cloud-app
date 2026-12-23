import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/dashboard/data/quick_link_model.dart';
import 'package:eurocloud/features/dashboard/presentation/providers/quick_links_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Customize Dashboard Shortcuts screen matching `customize_dashboard_shortcuts_alabaster`.
class QuickLinksConfigScreen extends ConsumerWidget {
  const QuickLinksConfigScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final linksState = ref.watch(quickLinksProvider);
    final notifier = ref.read(quickLinksProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.md,
                AppSpacing.pageMargin,
                AppSpacing.sm,
              ),
              child: AlabasterPageHeader(
                title: 'Customize Shortcuts',
                subtitle: 'Drag ≡ to reorder dashboard tiles',
                onBack: () => context.pop(),
                trailing: [
                  AlabasterCircleButton(
                    icon: isDark ? LucideIcons.sun : LucideIcons.moon,
                    onTap: () => ref
                        .read(activeAccountProvider.notifier)
                        .toggleLightDark(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: [
                  // Section 1: Pinned to Dashboard
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Pinned to Dashboard',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      StatusBadge(
                        label: '${linksState.pinned.length} active',
                        tone: StatusBadgeTone.positive,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AlabasterCard(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    child: linksState.pinned.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Text(
                              'No pinned shortcuts. Add modules below.',
                              textAlign: TextAlign.center,
                              style: textTheme.bodySmall,
                            ),
                          )
                        : ReorderableListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            buildDefaultDragHandles: false,
                            itemCount: linksState.pinned.length,
                            onReorderItem: notifier.reorderPinned,
                            itemBuilder: (context, index) {
                              final item = linksState.pinned[index];
                              return _ShortcutConfigRow(
                                key: ValueKey(item.id),
                                item: item,
                                index: index,
                                isPinned: true,
                                onAction: () => notifier.unpinShortcut(item),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Section 2: Available Modules
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Available Modules',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '${linksState.available.length} modules',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AlabasterCard(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    child: linksState.available.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Text(
                              'All available modules are pinned.',
                              textAlign: TextAlign.center,
                              style: textTheme.bodySmall,
                            ),
                          )
                        : Column(
                            children: linksState.available.map((item) {
                              return _ShortcutConfigRow(
                                key: ValueKey(item.id),
                                item: item,
                                index: 0,
                                isPinned: false,
                                onAction: () => notifier.pinShortcut(item),
                              );
                            }).toList(),
                          ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.9),
                border: Border(top: BorderSide(color: colors.outline)),
              ),
              child: FilledButton.icon(
                onPressed: () {
                  showAlabasterToast(
                    context,
                    'Layout saved (${linksState.pinned.length} pinned shortcuts)',
                  );
                  context.pop();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(
                  LucideIcons.check,
                  size: 18,
                  color: Colors.white,
                ),
                label: const Text('Save Layout'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortcutConfigRow extends StatelessWidget {
  const _ShortcutConfigRow({
    required this.item,
    required this.index,
    required this.isPinned,
    required this.onAction,
    super.key,
  });

  final QuickLinkShortcut item;
  final int index;
  final bool isPinned;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final (bg, fg) = item.resolveColors(colors);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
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
          if (isPinned) ...[
            ReorderableDragStartListener(
              index: index,
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: Icon(
                  LucideIcons.menu,
                  size: 18,
                  color: colors.onSurfaceMuted,
                ),
              ),
            ),
          ],
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: AppRadii.inputRadius,
            ),
            child: Icon(item.icon, size: 18, color: fg),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: textTheme.labelLarge),
                Text(item.subtitle, style: textTheme.bodySmall),
              ],
            ),
          ),
          InkWell(
            onTap: onAction,
            borderRadius: AppRadii.pillRadius,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isPinned ? colors.negativeTint : colors.positiveTint,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isPinned
                      ? colors.negative.withValues(alpha: 0.3)
                      : AppColors.mintEmerald.withValues(alpha: 0.3),
                ),
              ),
              child: Icon(
                isPinned ? LucideIcons.circleMinus : LucideIcons.plus,
                size: 18,
                color: isPinned ? colors.negative : colors.positive,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
