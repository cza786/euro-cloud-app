import 'package:eurocloud/core/l10n/app_localizations.dart';
import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/eurocloud_emblem.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/public_hub/data/post_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Posts & Announcements screen matching `posts_announcements_alabaster`.
class PostsScreen extends ConsumerWidget {
  const PostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.md,
            AppSpacing.pageMargin,
            AppSpacing.floatingDockClearance,
          ),
          children: [
            Row(
              children: [
                if (context.canPop()) ...[
                  AlabasterCircleButton(
                    icon: LucideIcons.arrowLeft,
                    onTap: () => context.pop(),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                const EuroCloudEmblem(showLabel: false),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Posts & Updates', style: textTheme.headlineMedium),
                      Text('EuroCloud Public Hub', style: textTheme.bodySmall),
                    ],
                  ),
                ),
                AlabasterCircleButton(
                  icon: isDark ? LucideIcons.sun : LucideIcons.moon,
                  onTap: () => ref
                      .read(activeAccountProvider.notifier)
                      .toggleLightDark(),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ...kMockPosts.map((post) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: AlabasterCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Image.asset(
                          post.imageAssetPath,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: colors.primaryTint,
                            alignment: Alignment.center,
                            child: Icon(
                              LucideIcons.newspaper,
                              color: colors.primary,
                              size: 36,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: StatusBadge(
                                    label: post.category,
                                    tone: post.isMintTag
                                        ? StatusBadgeTone.positive
                                        : StatusBadgeTone.warning,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Flexible(
                                  child: Text(
                                    post.timestamp,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.monoMd(
                                      color: colors.onSurfaceMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(post.title, style: textTheme.titleMedium),
                            if (post.arabicExcerpt != null) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Directionality(
                                textDirection: TextDirection.rtl,
                                child: Text(
                                  post.arabicExcerpt!,
                                  style: AppTypography.arabicMd(
                                    color: colors.onSurface,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              post.body,
                              style: textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceMuted,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            const Divider(),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    post.footerMeta,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall,
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () => showAlabasterToast(
                                    context,
                                    'Copied link: ${post.title}',
                                  ),
                                  icon: const Icon(
                                    LucideIcons.share2,
                                    size: 16,
                                  ),
                                  label: const Text('Share'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: AppSpacing.sm),
            Column(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: colors.positiveTint,
                  child: const Icon(
                    LucideIcons.circleCheck,
                    color: AppColors.mintEmerald,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(l10n.allCaughtUp, style: textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  'You have viewed all recent EuroCloud announcements.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
