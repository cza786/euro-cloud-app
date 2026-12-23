import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
              subtitle: 'PIN, Password & Biometrics',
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
                  ListTile(
                    title: Text('Password & 2FA', style: textTheme.titleMedium),
                    trailing: const StatusBadge(
                      label: 'Active',
                      tone: StatusBadgeTone.positive,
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
