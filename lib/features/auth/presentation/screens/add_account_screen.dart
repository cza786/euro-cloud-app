import 'package:eurocloud/core/config/app_config.dart';
import 'package:eurocloud/core/security/mfa_verification_sheet.dart';
import 'package:eurocloud/core/security/rbac_permissions.dart';
import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/status_badge.dart';
import 'package:eurocloud/features/auth/data/user_model.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Multi-Tenant SaaS Workspace Login & MFA Onboarding screen.
class AddAccountScreen extends ConsumerStatefulWidget {
  const AddAccountScreen({super.key});

  @override
  ConsumerState<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends ConsumerState<AddAccountScreen> {
  final _tenantCtrl = TextEditingController(text: 'aleppo-exchange.eurocloud.app');
  final _companyCtrl = TextEditingController(text: 'Al-Furat Financial Co.');
  final _emailCtrl = TextEditingController(text: 'treasury@alfurat.eurocloud.app');
  final _passwordCtrl = TextEditingController(text: '••••••••••••');
  String _branch = 'Aleppo HQ • USD';
  String _region = 'West Europe (Azure)';
  String _plan = 'Azure Enterprise SaaS';
  ErpRole _role = ErpRole.branchManager;
  bool _obscurePassword = true;
  bool _requireMfa = true;

  @override
  void dispose() {
    _tenantCtrl.dispose();
    _companyCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  String _computeInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'EC';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length.clamp(1, 2)).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  Future<void> _submit() async {
    final company = _companyCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final tenant = _tenantCtrl.text.trim();
    if (company.isEmpty || email.isEmpty || tenant.isEmpty) {
      showAlabasterToast(context, 'Enter tenant workspace, company, and email');
      return;
    }

    if (_requireMfa) {
      final verified = await showMfaVerificationSheet(
        context,
        actionTitle: 'Authenticate Workspace',
        subtitle:
            'Verify 2FA for $tenant before linking this tenant profile.',
      );
      if (!verified || !mounted) return;
    }

    final account = SavedAccount(
      id: 'tenant-${DateTime.now().millisecondsSinceEpoch}',
      initials: _computeInitials(company),
      name: company,
      email: email,
      role: _role,
      defaultBranch: _branch,
      tenantId: tenant,
      subscriptionPlan: _plan,
      azureRegion: _region,
      mfaEnabled: _requireMfa,
    );

    await ref.read(activeAccountProvider.notifier).addAndActivateAccount(account);
    if (!mounted) return;
    showAlabasterToast(context, 'Linked workspace: $company');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.md,
                AppSpacing.pageMargin,
                AppSpacing.sm,
              ),
              child: AlabasterPageHeader(
                title: 'Add Workspace',
                subtitle: AppConfig.cloudPlatform,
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
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: const BoxDecoration(
                      borderRadius: AppRadii.cardRadius,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.royalViolet,
                          AppColors.electricViolet,
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 22,
                          backgroundColor: Colors.white24,
                          child: Icon(
                            LucideIcons.cloud,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'EuroCloud SaaS Tenant',
                                style: textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                '$_region • Frontend Demo Mode',
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const StatusBadge(
                          label: 'MFA Ready',
                          tone: StatusBadgeTone.positive,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AlabasterCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tenant Credentials', style: textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.sm),
                        TextField(
                          controller: _tenantCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Tenant Workspace Domain',
                            prefixIcon: Icon(LucideIcons.globe, size: 18),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextField(
                          controller: _companyCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Organization / Exchange Name',
                            prefixIcon: Icon(LucideIcons.building2, size: 18),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'User Email',
                            prefixIcon: Icon(LucideIcons.mail, size: 18),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextField(
                          controller: _passwordCtrl,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(LucideIcons.keyRound, size: 18),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? LucideIcons.eye
                                    : LucideIcons.eyeOff,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AlabasterCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Subscription & Role', style: textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.sm),
                        DropdownButtonFormField<String>(
                          initialValue: _branch,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Default Branch & Currency',
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Aleppo HQ • USD',
                              child: Text('Aleppo HQ • USD'),
                            ),
                            DropdownMenuItem(
                              value: 'Istanbul Desk • TRY',
                              child: Text('Istanbul Desk • TRY'),
                            ),
                            DropdownMenuItem(
                              value: 'Damascus Hub • SYP',
                              child: Text('Damascus Hub • SYP'),
                            ),
                            DropdownMenuItem(
                              value: 'Dubai Deira • AED',
                              child: Text('Dubai Deira • AED'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _branch = v);
                          },
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        DropdownButtonFormField<ErpRole>(
                          initialValue: _role,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'RBAC Access Role',
                          ),
                          items: ErpRole.values
                              .map(
                                (r) => DropdownMenuItem(
                                  value: r,
                                  child: Text(r.label),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _role = v);
                          },
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        DropdownButtonFormField<String>(
                          initialValue: _region,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Azure Cloud Region',
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'West Europe (Azure)',
                              child: Text('West Europe (Azure)'),
                            ),
                            DropdownMenuItem(
                              value: 'UAE North (Azure)',
                              child: Text('UAE North (Azure)'),
                            ),
                            DropdownMenuItem(
                              value: 'Germany West Central (Azure)',
                              child: Text('Germany West Central (Azure)'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _region = v);
                          },
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        DropdownButtonFormField<String>(
                          initialValue: _plan,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'SaaS Subscription Plan',
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Azure Enterprise SaaS',
                              child: Text('Azure Enterprise SaaS'),
                            ),
                            DropdownMenuItem(
                              value: 'Multi-Branch Pro',
                              child: Text('Multi-Branch Pro'),
                            ),
                            DropdownMenuItem(
                              value: 'Free Trial Tenant',
                              child: Text('Free Trial Tenant'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _plan = v);
                          },
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Require 2FA Verification',
                            style: textTheme.labelLarge,
                          ),
                          subtitle: Text(
                            'Demo OTP: ${AppConfig.demoMfaCode}',
                            style: AppTypography.monoMd(
                              color: colors.onSurfaceMuted,
                            ),
                          ),
                          value: _requireMfa,
                          onChanged: (v) => setState(() => _requireMfa = v),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              decoration: BoxDecoration(
                color: colors.surfaceCard,
                border: Border(top: BorderSide(color: colors.outline)),
              ),
              child: FilledButton.icon(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(LucideIcons.shieldCheck, size: 18),
                label: const Text('Sign In & Link Workspace'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
