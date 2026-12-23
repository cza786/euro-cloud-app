import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:eurocloud/core/config/app_config.dart';
import 'package:eurocloud/core/config/app_router.dart';
import 'package:eurocloud/core/l10n/app_localizations.dart';
import 'package:eurocloud/core/theme/app_theme.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Root widget wiring Riverpod state, Alabaster/Obsidian themes, ARB L10n (EN/AR/TR RTL), and GoRouter.
class EuroCloudApp extends ConsumerWidget {
  const EuroCloudApp({super.key, this.useGoogleFonts = true});

  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountState = ref.watch(activeAccountProvider);
    final router = ref.watch(appRouterProvider);
    final isArabic = accountState.language == AppLanguage.arabic;

    return MaterialApp.router(
      title: '${AppConfig.appName} — ${AppConfig.appSubtitle}',
      debugShowCheckedModeBanner: false,
      themeMode: accountState.themeMode,
      theme: AppTheme.light(
        useGoogleFonts: useGoogleFonts,
        isArabicLocale: isArabic,
      ),
      darkTheme: AppTheme.dark(
        useGoogleFonts: useGoogleFonts,
        isArabicLocale: isArabic,
      ),
      locale: accountState.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}
