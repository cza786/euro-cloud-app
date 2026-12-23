// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Monexis — Financial ERP & Remittance Network';

  @override
  String get navMenu => 'Menu';

  @override
  String get navCenters => 'Centers';

  @override
  String get navHome => 'Home';

  @override
  String get navWallets => 'Wallets';

  @override
  String get navExchange => 'Exchange';

  @override
  String get enterPinCode => 'Enter PIN Code';

  @override
  String get unlockWorkspaceSubtitle => 'Unlock your active treasury workspace';

  @override
  String get pinHintSix => '6-Digit PIN (Demo: 123456)';

  @override
  String get pinHintFour => '4-Digit PIN (Demo: 1234)';

  @override
  String get pinInvalid => 'Incorrect PIN • Try again';

  @override
  String get pinVerified => 'PIN Verified • Unlocking workspace';

  @override
  String get forgotPin => 'Forgot PIN?';

  @override
  String get savedAccounts => 'Saved Accounts';

  @override
  String get switchBranchWorkspace => 'Switch branch or company workspace';

  @override
  String get addAccount => 'Add Account';

  @override
  String get availableLiquidity => 'Available Liquidity';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get customize => 'Customize';

  @override
  String get recentTransactions => 'Recent Transactions';

  @override
  String get seeAll => 'See All';

  @override
  String get lockSession => 'Lock Session';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get languages => 'Languages';

  @override
  String get stepDetails => '1. Details';

  @override
  String get stepPreview => '2. Preview';

  @override
  String get stepCompleted => '3. Completed';

  @override
  String get continueLabel => 'Continue';

  @override
  String get applyFilters => 'Apply Filters';

  @override
  String get resetAll => 'Reset All';

  @override
  String get allCaughtUp => 'All caught up';
}
