import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/chart_of_accounts/data/coa_node_model.dart';
import 'package:eurocloud/features/chart_of_accounts/data/coa_repo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Chart of Accounts Tree View matching `chart_of_accounts_tree_view_alabaster`.
class CoaTreeScreen extends ConsumerStatefulWidget {
  const CoaTreeScreen({super.key});

  @override
  ConsumerState<CoaTreeScreen> createState() => _CoaTreeScreenState();
}

class _CoaTreeScreenState extends ConsumerState<CoaTreeScreen> {
  final Set<String> _collapsed = {'20'};
  String _search = '';

  List<CoaNode> _flattenAll(List<CoaNode> nodes) {
    final result = <CoaNode>[];
    for (final n in nodes) {
      result.add(n);
      if (n.hasChildren) {
        result.addAll(_flattenAll(n.children));
      }
    }
    return result;
  }

  List<CoaNode> _visibleTree(List<CoaNode> nodes) {
    final result = <CoaNode>[];
    for (final n in nodes) {
      result.add(n);
      if (n.hasChildren && !_collapsed.contains(n.code)) {
        result.addAll(_visibleTree(n.children));
      }
    }
    return result;
  }

  (Color bg, Color fg) _levelColors(BuildContext context, int level) {
    final colors = context.appColors;
    return switch (level) {
      1 => (colors.primary, Colors.white),
      2 => (AppColors.softLilac, Colors.white),
      3 => (colors.primaryTint, colors.primary),
      _ => (colors.surfaceInput, colors.onSurface),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isSearching = _search.trim().isNotEmpty;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final coaNodes = ref.watch(coaTreeProvider);
    final items = isSearching
        ? _flattenAll(coaNodes).where((n) {
            final q = _search.toLowerCase();
            return n.code.toLowerCase().contains(q) ||
                n.name.toLowerCase().contains(q);
          }).toList()
        : _visibleTree(coaNodes);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/coa/add'),
        backgroundColor: colors.primary,
        foregroundColor: Colors.white,
        child: const Icon(LucideIcons.plus),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.md,
            AppSpacing.pageMargin,
            96,
          ),
          children: [
            AlabasterPageHeader(
              title: 'Chart of Accounts',
              subtitle: 'Master Hierarchy • 4 Levels',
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
            const SizedBox(height: AppSpacing.md),
            TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: 'Search account code (10101) or name...',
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
            ...items.map((node) {
              final indent = isSearching ? 0.0 : (node.level - 1) * 16.0;
              final (bg, fg) = _levelColors(context, node.level);
              final isCollapsed = _collapsed.contains(node.code);

              return Padding(
                padding: EdgeInsetsDirectional.only(
                  start: indent,
                  bottom: AppSpacing.xs,
                ),
                child: AlabasterCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  onTap: !isSearching && node.hasChildren
                      ? () => setState(() {
                          if (isCollapsed) {
                            _collapsed.remove(node.code);
                          } else {
                            _collapsed.add(node.code);
                          }
                        })
                      : null,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: AppRadii.smRadius,
                        ),
                        child: Text(
                          'L${node.level}',
                          style: textTheme.labelSmall?.copyWith(color: fg),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(node.name, style: textTheme.titleMedium),
                            Text(
                              node.code,
                              style: AppTypography.monoMd(
                                color: colors.onSurfaceMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!isSearching && node.hasChildren)
                        Icon(
                          isCollapsed
                              ? LucideIcons.chevronRight
                              : LucideIcons.chevronDown,
                          size: 18,
                          color: colors.onSurfaceMuted,
                        ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
