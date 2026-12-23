import 'dart:async';
import 'dart:math' as math;

import 'package:eurocloud/core/l10n/app_localizations.dart';
import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/core/theme/app_typography.dart';
import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/core/widgets/eurocloud_emblem.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/auth/presentation/providers/pin_provider.dart';
import 'package:eurocloud/features/auth/presentation/screens/account_switcher_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Account Switcher & 4/6-Digit PIN Lockscreen matching `account_switcher_pin_lock_alabaster`.
class PinLockScreen extends ConsumerStatefulWidget {
  const PinLockScreen({super.key});

  @override
  ConsumerState<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends ConsumerState<PinLockScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: MotionTokens.spring,
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _onDigitTap(String digit) async {
    unawaited(HapticFeedback.selectionClick());
    final notifier = ref.read(pinProvider.notifier);
    final unlocked = await notifier.appendDigit(digit);
    if (!unlocked && mounted && ref.read(pinProvider).hasError) {
      unawaited(HapticFeedback.heavyImpact());
      await _shakeController.forward(from: 0);
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (mounted) {
        notifier.clearAfterError();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final accountState = ref.watch(activeAccountProvider);
    final pinState = ref.watch(pinProvider);
    final account = accountState.activeAccount;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 410),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageMargin,
                        vertical: AppSpacing.md,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Top bar + Account Selector Pill
                          Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const SizedBox(
                                    width: AppSpacing.minTapTarget,
                                  ),
                                  const Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: EuroCloudEmblem(),
                                    ),
                                  ),
                                  AlabasterCircleButton(
                                    icon: isDark
                                        ? LucideIcons.sun
                                        : LucideIcons.moon,
                                    iconColor: colors.onSurfaceMuted,
                                    tooltip: 'Toggle light and dark theme',
                                    onTap: () => ref
                                        .read(activeAccountProvider.notifier)
                                        .toggleLightDark(),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              InkWell(
                                key: const Key('account-selector-pill'),
                                onTap: () =>
                                    showAccountSwitcherSheet(context, ref),
                                borderRadius: AppRadii.pillRadius,
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minHeight: 64,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: AppSpacing.xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surfaceCard,
                                    borderRadius: AppRadii.pillRadius,
                                    border: Border.all(color: colors.outline),
                                    boxShadow: [
                                      BoxShadow(
                                        color: colors.cardShadow,
                                        blurRadius: 28,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 22,
                                        backgroundColor: colors.primary,
                                        child: Text(
                                          account.initials,
                                          style: textTheme.labelLarge?.copyWith(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    account.name,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: account.isRtlName
                                                        ? AppTypography.arabicMd(
                                                            color: colors
                                                                .onSurface,
                                                          )
                                                        : textTheme.titleMedium,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                CircleAvatar(
                                                  radius: 4,
                                                  backgroundColor:
                                                      colors.primary,
                                                ),
                                              ],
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
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: colors.surfaceInput,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          LucideIcons.chevronDown,
                                          size: 16,
                                          color: colors.onSurfaceMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Center PIN Prompt + Electric Violet Dots + Status Feedback
                          Column(
                            children: [
                              Text(
                                l10n.enterPinCode,
                                style: textTheme.headlineLarge,
                              ),
                              const SizedBox(height: AppSpacing.micro),
                              Text(
                                l10n.unlockWorkspaceSubtitle,
                                textAlign: TextAlign.center,
                                style: textTheme.bodySmall,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AnimatedBuilder(
                                animation: _shakeController,
                                builder: (context, child) {
                                  final offset =
                                      math.sin(
                                        _shakeController.value * math.pi * 4,
                                      ) *
                                      8 *
                                      (1 - _shakeController.value);
                                  return Transform.translate(
                                    offset: Offset(offset, 0),
                                    child: child,
                                  );
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    accountState.pinLength,
                                    (i) {
                                      final filled = i < pinState.pin.length;
                                      return AnimatedContainer(
                                        duration: MotionTokens.tapPress,
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.xs,
                                        ),
                                        width: filled ? 18 : 16,
                                        height: filled ? 18 : 16,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: pinState.hasError
                                              ? AppColors.terracottaRose
                                              : filled
                                              ? colors.primary
                                              : Colors.transparent,
                                          border: Border.all(
                                            color: pinState.hasError
                                                ? AppColors.terracottaRose
                                                : filled
                                                ? colors.primary
                                                : colors.outline,
                                            width: 2,
                                          ),
                                          boxShadow:
                                              filled && !pinState.hasError
                                              ? [
                                                  BoxShadow(
                                                    color: colors.primary
                                                        .withValues(
                                                          alpha: 0.45,
                                                        ),
                                                    blurRadius: 14,
                                                  ),
                                                ]
                                              : null,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              SizedBox(
                                height: 28,
                                child: pinState.statusMessage != null
                                    ? Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.sm,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: pinState.hasError
                                              ? colors.negativeTint
                                              : colors.primaryTint,
                                          borderRadius: AppRadii.pillRadius,
                                        ),
                                        child: Text(
                                          pinState.statusMessage!,
                                          style: textTheme.labelSmall?.copyWith(
                                            color: pinState.hasError
                                                ? colors.negative
                                                : colors.primary,
                                          ),
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),

                          // 3x4 Numeric Keypad + Footer Links
                          Column(
                            children: [
                              for (final row in const [
                                ['1', '2', '3'],
                                ['4', '5', '6'],
                                ['7', '8', '9'],
                              ])
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  child: Row(
                                    children: [
                                      for (var i = 0; i < row.length; i++) ...[
                                        if (i > 0)
                                          const SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: _KeypadNumberButton(
                                            digit: row[i],
                                            onTap: () => _onDigitTap(row[i]),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              Row(
                                children: [
                                  Expanded(
                                    child: _KeypadActionButton(
                                      tooltip: 'Biometric Unlock',
                                      icon: LucideIcons.scanFace,
                                      onTap: accountState.biometricsEnabled
                                          ? () => ref
                                                .read(pinProvider.notifier)
                                                .unlockWithBiometrics()
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: _KeypadNumberButton(
                                      digit: '0',
                                      onTap: () => _onDigitTap('0'),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: _KeypadActionButton(
                                      tooltip: 'Backspace',
                                      icon: LucideIcons.delete,
                                      onTap: () => ref
                                          .read(pinProvider.notifier)
                                          .backspace(),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: TextButton.icon(
                                      onPressed: () {
                                        ref
                                            .read(pinProvider.notifier)
                                            .clearAfterError();
                                        ref
                                            .read(
                                              activeAccountProvider.notifier,
                                            )
                                            .togglePinLength();
                                      },
                                      icon: Icon(
                                        LucideIcons.shieldCheck,
                                        size: 16,
                                        color: colors.primary,
                                      ),
                                      label: Text(
                                        accountState.pinLength == 6
                                            ? l10n.pinHintSix
                                            : l10n.pinHintFour,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.labelSmall,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => ref
                                        .read(pinProvider.notifier)
                                        .showInfoMessage(
                                          'PIN reset link sent to active email',
                                        ),
                                    child: Text(
                                      l10n.forgotPin,
                                      style: textTheme.labelSmall?.copyWith(
                                        color: colors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _KeypadNumberButton extends StatelessWidget {
  const _KeypadNumberButton({required this.digit, required this.onTap});

  final String digit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.cardRadius,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: colors.surfaceCard,
          borderRadius: AppRadii.cardRadius,
          border: Border.all(color: colors.outline),
          boxShadow: [
            BoxShadow(
              color: colors.cardShadow,
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          digit,
          style: AppTypography.monoLg(color: colors.onSurface),
        ),
      ),
    );
  }
}

class _KeypadActionButton extends StatelessWidget {
  const _KeypadActionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.cardRadius,
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: colors.surfaceInput.withValues(alpha: 0.7),
            borderRadius: AppRadii.cardRadius,
            border: Border.all(color: colors.outline),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 24, color: colors.onSurface),
        ),
      ),
    );
  }
}
