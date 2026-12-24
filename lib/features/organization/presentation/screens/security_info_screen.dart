import 'package:eurocloud/core/security/mfa_verification_sheet.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Security Info settings sub-screen matching `app_settings_hub_alabaster`.
class SecurityInfoScreen extends ConsumerWidget {
  const SecurityInfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final prefs = ref.watch(activeAccountProvider);
    final notifier = ref.read(activeAccountProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            AlabasterPageHeader(
              title: 'Security Info',
              subtitle: 'PIN, MFA (2FA) & Biometrics',
              onBack: () => context.pop(),
            ),
            const SizedBox(height: AppSpacing.lg),
            AlabasterCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile.adaptive(
                    title: Text(
                      '6-Digit Quick PIN',
                      style: textTheme.titleMedium,
                    ),
                    value: prefs.pinEnabled,
                    onChanged: notifier.setPinEnabled,
                  ),
                  const Divider(),
                  SwitchListTile.adaptive(
                    title: Text(
                      'Biometric Unlock',
                      style: textTheme.titleMedium,
                    ),
                    value: prefs.biometricsEnabled,
                    onChanged: notifier.setBiometricsEnabled,
                  ),
                  const Divider(),
                  SwitchListTile.adaptive(
                    title: Text(
                      'Multi-Factor Auth (2FA)',
                      style: textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      'Require OTP for workspace login & high-value approvals',
                      style: textTheme.bodySmall,
                    ),
                    value: prefs.mfaEnabled,
                    onChanged: (enabled) async {
                      final ok = await showMfaVerificationSheet(
                        context,
                        actionTitle: enabled
                            ? 'Enable 2FA Guard'
                            : 'Disable 2FA Guard',
                      );
                      if (ok) {
                        notifier.setMfaEnabled(enabled);
                        if (context.mounted) {
                          showAlabasterToast(
                            context,
                            enabled ? '2FA Guard active' : '2FA Guard paused',
                          );
                        }
                      }
                    },
                  ),
                  const Divider(),
                  ListTile(
                    onTap: () async {
                      final ok = await showMfaVerificationSheet(
                        context,
                        actionTitle: 'Test 2FA Authenticator',
                      );
                      if (ok && context.mounted) {
                        showAlabasterToast(context, '2FA Authenticator verified');
                      }
                    },
                    title: Text('Authenticator & Backup OTP', style: textTheme.titleMedium),
                    subtitle: Text('Tap to verify OTP flow', style: textTheme.bodySmall),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StatusBadge(
                          label: prefs.mfaEnabled ? 'Active' : 'Paused',
                          tone: prefs.mfaEnabled
                              ? StatusBadgeTone.positive
                              : StatusBadgeTone.warning,
                        ),
                        const SizedBox(width: 4),
                        const Icon(LucideIcons.chevronRight, size: 16),
                      ],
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
