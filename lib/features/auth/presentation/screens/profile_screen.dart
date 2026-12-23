import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// User Profile screen matching `user_profile_alabaster`.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late String _gender;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(activeAccountProvider).profile;
    _nameCtrl = TextEditingController(text: profile.fullName);
    _emailCtrl = TextEditingController(text: profile.email);
    _phoneCtrl = TextEditingController(text: profile.phone);
    _gender = profile.gender;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final current = ref.read(activeAccountProvider).profile;
    await ref
        .read(activeAccountProvider.notifier)
        .updateProfile(
          current.copyWith(
            fullName: _nameCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
            phone: _phoneCtrl.text.trim(),
            gender: _gender,
          ),
        );
    if (mounted) {
      showAlabasterToast(context, 'Profile updated');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final profile = ref.watch(activeAccountProvider).profile;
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
                title: 'Profile',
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
                  AlabasterCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.electricViolet,
                                    AppColors.royalViolet,
                                  ],
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.softLilac.withValues(
                                    alpha: 0.45,
                                  ),
                                  width: 4,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                profile.initials,
                                style: textTheme.headlineLarge?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Positioned(
                              right: -2,
                              bottom: -2,
                              child: InkWell(
                                onTap: () => showAlabasterToast(
                                  context,
                                  'Avatar picker ready',
                                ),
                                borderRadius: AppRadii.pillRadius,
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: colors.surfaceCard,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: colors.outline),
                                  ),
                                  child: Icon(
                                    LucideIcons.camera,
                                    size: 16,
                                    color: colors.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(profile.fullName, style: textTheme.headlineMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          alignment: WrapAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primaryTint,
                                borderRadius: AppRadii.pillRadius,
                              ),
                              child: Text(
                                profile.roleLabel,
                                style: textTheme.labelSmall?.copyWith(
                                  color: colors.primary,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceInput,
                                borderRadius: AppRadii.pillRadius,
                              ),
                              child: Text(
                                profile.joinedLabel,
                                style: textTheme.labelSmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AlabasterCard(
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        DropdownButtonFormField<String>(
                          initialValue: _gender,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Gender',
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Male',
                              child: Text('Male'),
                            ),
                            DropdownMenuItem(
                              value: 'Female',
                              child: Text('Female'),
                            ),
                            DropdownMenuItem(
                              value: 'Prefer not to say',
                              child: Text('Prefer not to say'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _gender = val);
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(labelText: 'Email'),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          style: AppTypography.monoMd(color: colors.onSurface),
                          decoration: const InputDecoration(
                            labelText: 'Phone No',
                          ),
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
                color: colors.surface.withValues(alpha: 0.9),
                border: Border(top: BorderSide(color: colors.outline)),
              ),
              child: FilledButton.icon(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(
                  LucideIcons.check,
                  size: 18,
                  color: Colors.white,
                ),
                label: const Text('Update Profile'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
