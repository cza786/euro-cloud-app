import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/features/organization/data/settings_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// KYC Verification settings sub-screen matching `app_settings_hub_alabaster`.
class KycSettingsScreen extends ConsumerWidget {
  const KycSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final verified = ref.watch(organizationSettingsProvider).kycVerified;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            AlabasterPageHeader(
              title: 'KYC Verification',
              subtitle: 'Identity & License Status',
              onBack: () => context.pop(),
            ),
            const SizedBox(height: AppSpacing.lg),
            AlabasterCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Branch Compliance',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      StatusBadge(
                        label: verified ? 'Verified ✓' : 'Pending',
                        tone: verified
                            ? StatusBadgeTone.positive
                            : StatusBadgeTone.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Aleppo HQ • Tier-1 Remittance & FX Treasury License',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton(
                    onPressed: () => ref
                        .read(organizationSettingsProvider.notifier)
                        .toggleKycDemo(),
                    child: const Text('Toggle Verified / Pending Demo'),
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
