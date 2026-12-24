import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/export_preview_sheet.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/features/remittance/data/remittance_model.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Tear-off digital receipt matching `digital_receipt_step_3_alabaster`.
class ReceiptShareCard extends StatelessWidget {
  const ReceiptShareCard({
    required this.draft,
    required this.receiptNo,
    required this.pinCode,
    required this.onNewTransfer,
    super.key,
  });

  final RemittanceDraft draft;
  final String receiptNo;
  final String pinCode;
  final VoidCallback onNewTransfer;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final p = draft.currencyPrefix;

    return Column(
      children: [
        // Hero Burst
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: colors.positiveTint,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.mintEmerald.withValues(alpha: 0.35),
              width: 2,
            ),
          ),
          child: const Icon(
            LucideIcons.circleCheck,
            size: 34,
            color: AppColors.mintEmerald,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text('Transfer Dispatched', style: textTheme.headlineMedium),
        const SizedBox(height: 2),
        Text('Dec 21, 2026 • 16:46 UTC', style: textTheme.bodySmall),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          alignment: WrapAlignment.center,
          children: [
            InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: receiptNo));
                showAlabasterToast(context, 'Copied $receiptNo');
              },
              borderRadius: AppRadii.pillRadius,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceCard,
                  borderRadius: AppRadii.pillRadius,
                  border: Border.all(color: colors.outline),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      receiptNo,
                      style: AppTypography.monoMd(color: colors.onSurface),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      LucideIcons.copy,
                      size: 14,
                      color: colors.onSurfaceMuted,
                    ),
                  ],
                ),
              ),
            ),
            StatusBadge(label: 'PIN: $pinCode', tone: StatusBadgeTone.warning),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        // Tear-off receipt card
        AlabasterCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Net Total Paid', style: textTheme.bodySmall),
                      Text(
                        '$p${RemittanceDraft.formatMoney(draft.netTotal)}',
                        style: textTheme.displayMedium,
                      ),
                    ],
                  ),
                  const StatusBadge(
                    label: 'Verified',
                    tone: StatusBadgeTone.positive,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              // Dashed tear-off divider
              LayoutBuilder(
                builder: (context, constraints) {
                  final dashes = (constraints.maxWidth / 10).floor();
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      dashes,
                      (_) => Container(
                        width: 5,
                        height: 1.5,
                        color: colors.outline,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              _ReceiptRow(label: 'Sender', value: draft.senderName),
              const SizedBox(height: AppSpacing.xs),
              _ReceiptRow(label: 'Beneficiary', value: draft.beneficiaryName),
              const SizedBox(height: AppSpacing.xs),
              _ReceiptRow(
                label: 'Payment Center',
                value: draft.paymentPointCenter,
              ),
              const SizedBox(height: AppSpacing.xs),
              _ReceiptRow(
                label: 'Principal / Fee',
                value:
                    '$p${draft.amount.toStringAsFixed(2)} + $p${draft.commissionAmount.toStringAsFixed(2)}',
                mono: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => showExportPreviewSheet(
                  context,
                  title: 'Share Remittance Receipt',
                  subtitle: '$receiptNo • WhatsApp / Messenger Card',
                  qrPayload:
                      'eurocloud://pay?to=${Uri.encodeComponent(draft.beneficiaryName)}&desk=${Uri.encodeComponent(draft.paymentPointCenter)}&curr=${draft.currencyCode}&amt=${draft.netTotal.toStringAsFixed(2)}&ref=$receiptNo',
                  summaryRows: [
                    ('Receipt No.', receiptNo),
                    ('PIN Code', pinCode),
                    ('Sender', draft.senderName),
                    ('Beneficiary', draft.beneficiaryName),
                    ('Net Total', '$p${RemittanceDraft.formatMoney(draft.netTotal)}'),
                  ],
                  exportText:
                      'EuroCloud Receipt $receiptNo | PIN: $pinCode | Sender: ${draft.senderName} | Beneficiary: ${draft.beneficiaryName} | Net: $p${RemittanceDraft.formatMoney(draft.netTotal)}',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.positiveTint,
                  foregroundColor: colors.positive,
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(LucideIcons.messageCircle, size: 18),
                label: const Text('WhatsApp Share'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => showExportPreviewSheet(
                  context,
                  title: 'PDF Voucher Preview',
                  subtitle: 'Official Branch Receipt • $receiptNo',
                  qrPayload:
                      'eurocloud://receipt?no=$receiptNo&pin=$pinCode',
                  summaryRows: [
                    ('Receipt No.', receiptNo),
                    ('Payment Point', draft.paymentPointCenter),
                    ('Principal', '$p${draft.amount.toStringAsFixed(2)}'),
                    ('Commission', '$p${draft.commissionAmount.toStringAsFixed(2)}'),
                    ('Net Paid', '$p${RemittanceDraft.formatMoney(draft.netTotal)}'),
                  ],
                  exportText:
                      'EUROCLOUD VOUCHER $receiptNo | Point: ${draft.paymentPointCenter} | Amount: $p${RemittanceDraft.formatMoney(draft.netTotal)}',
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                  side: BorderSide(color: colors.outline),
                ),
                icon: const Icon(LucideIcons.printer, size: 18),
                label: const Text('Print PDF'),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        FilledButton.icon(
          onPressed: onNewTransfer,
          style: FilledButton.styleFrom(
            backgroundColor: colors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
            shape: const StadiumBorder(),
          ),
          icon: const Icon(
            LucideIcons.plus,
            size: 18,
            color: Colors.white,
          ),
          label: const Text('New Transfer'),
        ),
      ],
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    this.mono = false,
  });

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: textTheme.bodySmall),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: mono
                ? AppTypography.monoMd(color: colors.onSurface)
                : textTheme.labelLarge,
          ),
        ),
      ],
    );
  }
}
