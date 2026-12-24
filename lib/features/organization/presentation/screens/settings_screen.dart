import 'package:eurocloud/core/config/app_config.dart';
import 'package:eurocloud/core/l10n/app_localizations.dart';
import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/auth/presentation/screens/add_account_screen.dart';
import 'package:eurocloud/features/organization/data/settings_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// App Settings Hub matching `app_settings_hub_alabaster`.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _activeSub = 'main'; // main, appearance, languages, defaults

  void _back() {
    if (_activeSub != 'main') {
      setState(() => _activeSub = 'main');
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(activeAccountProvider);
    final orgSettings = ref.watch(organizationSettingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final title = switch (_activeSub) {
      'appearance' => l10n.appearance,
      'languages' => l10n.languages,
      'defaults' => 'Default Time Periods',
      _ => l10n.settings,
    };

    final appearanceLabel = switch (prefs.themeMode) {
      ThemeMode.dark => 'Matte Obsidian',
      ThemeMode.system => 'System',
      ThemeMode.light => 'Alabaster Light',
    };

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            AlabasterPageHeader(
              title: title,
              subtitle: 'Preferences, Security & KYC',
              onBack: _back,
              trailing: [
                AlabasterCircleButton(
                  icon: isDark ? LucideIcons.sun : LucideIcons.moon,
                  onTap: () => ref
                      .read(activeAccountProvider.notifier)
                      .toggleLightDark(),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            if (_activeSub == 'main') ...[
              Text('IDENTITY & ACCESS', style: textTheme.labelSmall),
              const SizedBox(height: AppSpacing.xs),
              AlabasterCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _SettingsRow(
                      icon: LucideIcons.shieldCheck,
                      iconBg: colors.positiveTint,
                      title: 'KYC Verification',
                      subtitle: 'Identity & Branch License',
                      trailing: StatusBadge(
                        label: orgSettings.kycVerified ? 'Verified' : 'Pending',
                        tone: orgSettings.kycVerified
                            ? StatusBadgeTone.positive
                            : StatusBadgeTone.warning,
                      ),
                      onTap: () => context.push('/organization/kyc'),
                    ),
                    const Divider(),
                    _SettingsRow(
                      icon: LucideIcons.userPlus,
                      iconBg: colors.warningTint,
                      title: l10n.addAccount,
                      subtitle: 'Link tenant SaaS workspace',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AddAccountScreen(),
                        ),
                      ),
                    ),
                    const Divider(),
                    _SettingsRow(
                      icon: LucideIcons.lock,
                      iconBg: colors.negativeTint,
                      title: 'Security Info',
                      subtitle: 'PIN, Password & Biometrics',
                      onTap: () => context.push('/organization/security'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              Text('CLOUD SAAS WORKSPACE', style: textTheme.labelSmall),
              const SizedBox(height: AppSpacing.xs),
              AlabasterCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colors.primaryTint,
                            borderRadius: AppRadii.inputRadius,
                          ),
                          child: Icon(
                            LucideIcons.cloud,
                            size: 20,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                prefs.activeAccount.subscriptionPlan,
                                style: textTheme.titleMedium,
                              ),
                              Text(
                                '${prefs.activeAccount.tenantId} • ${prefs.activeAccount.azureRegion}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        StatusBadge(
                          label: prefs.lastSyncLabel,
                          tone: StatusBadgeTone.positive,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: () {
                        ref
                            .read(activeAccountProvider.notifier)
                            .markCloudSynced();
                        showAlabasterToast(
                          context,
                          'Workspace snapshot synced locally',
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(42),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(LucideIcons.refreshCw, size: 15),
                      label: const Text('Sync Tenant State (Demo)'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              Text('PREFERENCES', style: textTheme.labelSmall),
              const SizedBox(height: AppSpacing.xs),
              AlabasterCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _SettingsRow(
                      icon: LucideIcons.palette,
                      iconBg: colors.surfaceInput,
                      title: l10n.appearance,
                      subtitle: appearanceLabel,
                      onTap: () => setState(() => _activeSub = 'appearance'),
                    ),
                    const Divider(),
                    _SettingsRow(
                      icon: LucideIcons.languages,
                      iconBg: colors.positiveTint,
                      title: l10n.languages,
                      subtitle: prefs.language.label,
                      onTap: () => setState(() => _activeSub = 'languages'),
                    ),
                    const Divider(),
                    _SettingsRow(
                      icon: LucideIcons.calendarClock,
                      iconBg: colors.warningTint,
                      title: 'Default Time Periods',
                      subtitle: 'Per-module report windows',
                      onTap: () => setState(() => _activeSub = 'defaults'),
                    ),
                    const Divider(),
                    _SettingsRow(
                      icon: LucideIcons.coins,
                      iconBg: colors.positiveTint,
                      title: 'Currency Asset Manager',
                      subtitle: 'Manage fiat, crypto & metal ledgers',
                      onTap: () => context.push('/organization/currencies'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              AlabasterCard(
                onTap: () => _showAboutAppDialog(context),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: colors.primaryTint,
                        borderRadius: AppRadii.inputRadius,
                      ),
                      child: Icon(
                        LucideIcons.info,
                        size: 18,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'About ${AppConfig.appName} ERP',
                            style: textTheme.titleMedium,
                          ),
                          Text(
                            'v${AppConfig.appVersion} • Build ${AppConfig.buildNumber}',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const StatusBadge(
                      label: 'Up to date',
                      tone: StatusBadgeTone.positive,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              FilledButton.icon(
                onPressed: ref.read(activeAccountProvider.notifier).lockSession,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.negative,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(LucideIcons.logOut, size: 18),
                label: Text(l10n.lockSession),
              ),
            ] else if (_activeSub == 'appearance') ...[
              AlabasterCard(
                child: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Alabaster Light'),
                      icon: Icon(LucideIcons.sun, size: 16),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Matte Obsidian'),
                      icon: Icon(LucideIcons.moon, size: 16),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'),
                      icon: Icon(LucideIcons.smartphone, size: 16),
                    ),
                  ],
                  selected: {prefs.themeMode},
                  onSelectionChanged: (sel) => ref
                      .read(activeAccountProvider.notifier)
                      .setThemeMode(sel.first),
                ),
              ),
            ] else if (_activeSub == 'languages') ...[
              AlabasterCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: List.generate(AppLanguage.values.length, (i) {
                    final lang = AppLanguage.values[i];
                    final selected = prefs.language == lang;
                    return Column(
                      children: [
                        if (i > 0) const Divider(),
                        ListTile(
                          title: Text(lang.label, style: textTheme.titleMedium),
                          trailing: selected
                              ? const StatusBadge(
                                  label: 'Active',
                                  tone: StatusBadgeTone.obsidianGold,
                                )
                              : StatusBadge(
                                  label: lang.isRtl ? 'RTL' : 'LTR',
                                  tone: lang.isRtl
                                      ? StatusBadgeTone.warning
                                      : StatusBadgeTone.neutral,
                                ),
                          onTap: () {
                            ref
                                .read(activeAccountProvider.notifier)
                                .setLanguage(lang);
                            setState(() => _activeSub = 'main');
                          },
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ] else ...[
              ...orgSettings.moduleDefaultPeriods.keys.map((moduleName) {
                final selectedPeriod = orgSettings.periodFor(moduleName);
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: AlabasterCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(moduleName, style: textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children:
                              const [
                                'Today',
                                'Yesterday',
                                'Last 7 days',
                                '15 Days',
                                'This Month',
                                '60 Days',
                                '90 Days',
                                '180 Days',
                              ].map((p) {
                                return ChoiceChip(
                                  label: Text(p),
                                  selected: selectedPeriod == p,
                                  onSelected: (_) => ref
                                      .read(
                                        organizationSettingsProvider.notifier,
                                      )
                                      .setModuleDefaultPeriod(moduleName, p),
                                );
                              }).toList(),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  void _showAboutAppDialog(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    showDialog<void>(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: const Text('EUROCLOUD'),
        content: SingleChildScrollView(
          child: Text(
            'A PLUS FOR INFORMATION TEKNOLOJI IC VE DIS TICARET LTD SIRKETI '
            'and its affiliates provide access to the EuroCloud platform and '
            'services subject to the applicable Terms of Use and Privacy Policy.\n\n'
            'Trademark Notice: EuroCloud and related graphics, logos, and service '
            'names are trademarks of A PLUS FOR INFORMATION TEKNOLOJI IC VE DIS '
            'TICARET LTD SIRKETI.\n\n'
            'Version ${AppConfig.appVersion} • Build ${AppConfig.buildNumber}',
            style: textTheme.bodyMedium,
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dlgCtx).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: context.appColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: AppRadii.inputRadius,
              ),
              child: Icon(icon, size: 20, color: colors.primary),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleMedium),
                  Text(subtitle, style: textTheme.bodySmall),
                ],
              ),
            ),
            if (trailing != null) ...[
              trailing!,
              const SizedBox(width: AppSpacing.xs),
            ],
            Icon(
              LucideIcons.chevronRight,
              size: 16,
              color: colors.onSurfaceMuted,
            ),
          ],
        ),
      ),
    );
  }
}
