import 'package:eurocloud/core/config/app_config.dart';
import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive Multi-Factor Authentication (2FA / OTP) verification sheet
/// used for sensitive operations, workspace login, and security toggles.
Future<bool> showMfaVerificationSheet(
  BuildContext context, {
  required String actionTitle,
  String subtitle = 'Enter the 6-digit authenticator code to authorize.',
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.appColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
    ),
    builder: (ctx) => _MfaSheet(actionTitle: actionTitle, subtitle: subtitle),
  );
  return result ?? false;
}

class _MfaSheet extends StatefulWidget {
  const _MfaSheet({required this.actionTitle, required this.subtitle});

  final String actionTitle;
  final String subtitle;

  @override
  State<_MfaSheet> createState() => _MfaSheetState();
}

class _MfaSheetState extends State<_MfaSheet> {
  final _otpCtrl = TextEditingController();
  String _channel = 'Authenticator';
  String? _error;

  @override
  void dispose() {
    _otpCtrl.dispose();
    super.dispose();
  }

  void _verify() {
    final code = _otpCtrl.text.trim();
    if (code == AppConfig.demoMfaCode || code == AppConfig.demoPin) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _error =
          'Invalid OTP code. Use ${AppConfig.demoMfaCode} or ${AppConfig.demoPin} for demo.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: colors.primaryTint,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        LucideIcons.shieldCheck,
                        size: 18,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    const StatusBadge(
                      label: 'MFA • 2FA Guard',
                      tone: StatusBadgeTone.positive,
                    ),
                  ],
                ),
                AlabasterCircleButton(
                  icon: LucideIcons.x,
                  onTap: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(widget.actionTitle, style: textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              widget.subtitle,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              children: ['Authenticator', 'SMS OTP', 'Email Token'].map((ch) {
                return ChoiceChip(
                  label: Text(ch),
                  selected: _channel == ch,
                  onSelected: (_) => setState(() => _channel = ch),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _otpCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              style: AppTypography.monoLg(color: colors.onSurface),
              decoration: InputDecoration(
                labelText: '6-Digit Verification Code',
                hintText: AppConfig.demoMfaCode,
                helperText:
                    'Demo OTP: ${AppConfig.demoMfaCode} (or ${AppConfig.demoPin})',
                errorText: _error,
              ),
              onSubmitted: (_) => _verify(),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _otpCtrl.text = AppConfig.demoMfaCode;
                      setState(() => _error = null);
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Auto-Fill Demo'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton(
                    onPressed: _verify,
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Verify 2FA'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
