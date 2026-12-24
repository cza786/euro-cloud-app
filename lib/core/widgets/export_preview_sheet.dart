import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/features/payments/presentation/widgets/qr_matrix_widget.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive Export / Share Preview Sheet replacing stub export toasts.
Future<void> showExportPreviewSheet(
  BuildContext context, {
  required String title,
  required String subtitle,
  required List<(String label, String value)> summaryRows,
  required String exportText,
  String? qrPayload,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.appColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
    ),
    builder: (sheetCtx) {
      final colors = sheetCtx.appColors;
      final textTheme = Theme.of(sheetCtx).textTheme;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: textTheme.headlineMedium),
                        Text(subtitle, style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                  AlabasterCircleButton(
                    icon: LucideIcons.x,
                    onTap: () => Navigator.of(sheetCtx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (qrPayload != null) ...[
                Center(
                  child: QrMatrixWidget(
                    payload: qrPayload,
                    size: 148,
                    foregroundColor: AppColors.royalViolet,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.surfaceInput,
                  borderRadius: AppRadii.inputRadius,
                  border: Border.all(color: colors.outline),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Document Summary', style: textTheme.labelLarge),
                        const StatusBadge(
                          label: 'PDF / CSV Ready',
                          tone: StatusBadgeTone.positive,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ...summaryRows.map((row) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(row.$1, style: textTheme.bodySmall),
                            const SizedBox(width: AppSpacing.sm),
                            Flexible(
                              child: Text(
                                row.$2,
                                textAlign: TextAlign.end,
                                style: AppTypography.monoMd(
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: exportText));
                        Navigator.of(sheetCtx).pop();
                        showAlabasterToast(
                          context,
                          'Copied report data to clipboard',
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(LucideIcons.copy, size: 16),
                      label: const Text('Copy Text / CSV'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: exportText));
                        Navigator.of(sheetCtx).pop();
                        showAlabasterToast(
                          context,
                          '$title snapshot exported',
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(LucideIcons.download, size: 16),
                      label: const Text('Save Snapshot'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
