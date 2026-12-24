import 'package:eurocloud/core/l10n/app_localizations.dart';
import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/auth/presentation/screens/add_account_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom sheet displaying saved company/branch accounts with delete support (PDF p.2).
Future<void> showAccountSwitcherSheet(BuildContext context, WidgetRef ref) {
  final colors = context.appColors;
  final textTheme = Theme.of(context).textTheme;
  final l10n = AppLocalizations.of(context);

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: colors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
    ),
    builder: (sheetContext) {
      return Consumer(
        builder: (ctx, modalRef, _) {
          final accountState = modalRef.watch(activeAccountProvider);
          final accounts = accountState.savedAccounts;
          final activeId = accountState.activeAccountId;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colors.outline,
                        borderRadius: AppRadii.pillRadius,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.savedAccounts,
                              style: textTheme.headlineMedium,
                            ),
                            Text(
                              l10n.switchBranchWorkspace,
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      AlabasterCircleButton(
                        icon: LucideIcons.x,
                        onTap: () => Navigator.of(sheetContext).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ...accounts.map((account) {
                    final selected = account.id == activeId;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: InkWell(
                        onTap: () {
                          modalRef
                              .read(activeAccountProvider.notifier)
                              .selectAccount(account);
                          Navigator.of(sheetContext).pop();
                        },
                        borderRadius: AppRadii.inputRadius,
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 64),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? colors.primaryTint
                                : colors.surface,
                            borderRadius: AppRadii.inputRadius,
                            border: Border.all(
                              color: selected
                                  ? colors.primary.withValues(alpha: 0.35)
                                  : colors.outline,
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: selected
                                    ? colors.primary
                                    : colors.surfaceInput,
                                child: Text(
                                  account.initials,
                                  style: textTheme.labelLarge?.copyWith(
                                    color: selected
                                        ? Colors.white
                                        : colors.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      account.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: account.isRtlName
                                          ? AppTypography.arabicMd(
                                              color: colors.onSurface,
                                            )
                                          : textTheme.titleMedium,
                                    ),
                                    Text(
                                      account.email,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (selected)
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor: colors.primary,
                                  child: const Icon(
                                    LucideIcons.check,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                )
                              else
                                IconButton(
                                  tooltip: 'Remove account',
                                  onPressed: () {
                                    modalRef
                                        .read(activeAccountProvider.notifier)
                                        .removeSavedAccount(account.id);
                                    showAlabasterToast(
                                      context,
                                      'Removed ${account.email}',
                                    );
                                  },
                                  icon: Icon(
                                    LucideIcons.trash2,
                                    size: 18,
                                    color: colors.negative,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: AppSpacing.xs),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AddAccountScreen(),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      minimumSize: const Size.fromHeight(48),
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(LucideIcons.plus, size: 16),
                    label: Text(l10n.addAccount),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
