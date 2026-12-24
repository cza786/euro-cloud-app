import 'package:eurocloud/core/config/app_config.dart';
import 'package:eurocloud/core/security/rbac_permissions.dart';
import 'package:eurocloud/features/auth/data/auth_repo.dart';
import 'package:eurocloud/features/auth/data/mock_auth_repo.dart';
import 'package:eurocloud/features/auth/data/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Supported interface languages (English LTR, Turkish LTR, Arabic RTL).
enum AppLanguage {
  english(Locale('en'), 'English (LTR)', false),
  turkish(Locale('tr'), 'Türkçe (LTR)', false),
  arabic(Locale('ar'), 'عربي (RTL)', true);

  const AppLanguage(this.locale, this.label, this.isRtl);

  final Locale locale;
  final String label;
  final bool isRtl;

  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (lang) => lang.locale.languageCode == code,
      orElse: () => AppLanguage.english,
    );
  }
}

@immutable
class ActiveAccountState {
  const ActiveAccountState({
    required this.profile,
    this.savedAccounts = MockAuthRepo.defaultAccounts,
    this.themeMode = ThemeMode.light,
    this.language = AppLanguage.english,
    this.activeAccountId = 'rohin-main',
    this.activeBranchLabel = AppConfig.defaultBranch,
    this.isUnlocked = false,
    this.pinEnabled = true,
    this.biometricsEnabled = true,
    this.mfaEnabled = true,
    this.pinLength = 6,
    this.lastSyncLabel = 'Synced • Just now',
  });

  final UserProfile profile;
  final List<SavedAccount> savedAccounts;
  final ThemeMode themeMode;
  final AppLanguage language;
  final String activeAccountId;
  final String activeBranchLabel;
  final bool isUnlocked;
  final bool pinEnabled;
  final bool biometricsEnabled;
  final bool mfaEnabled;
  final int pinLength;
  final String lastSyncLabel;

  SavedAccount get activeAccount => savedAccounts.firstWhere(
    (a) => a.id == activeAccountId,
    orElse: () => savedAccounts.first,
  );

  ErpRole get activeRole => activeAccount.role;
  Locale get locale => language.locale;

  ActiveAccountState copyWith({
    UserProfile? profile,
    List<SavedAccount>? savedAccounts,
    ThemeMode? themeMode,
    AppLanguage? language,
    String? activeAccountId,
    String? activeBranchLabel,
    bool? isUnlocked,
    bool? pinEnabled,
    bool? biometricsEnabled,
    bool? mfaEnabled,
    int? pinLength,
    String? lastSyncLabel,
  }) {
    return ActiveAccountState(
      profile: profile ?? this.profile,
      savedAccounts: savedAccounts ?? this.savedAccounts,
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      activeAccountId: activeAccountId ?? this.activeAccountId,
      activeBranchLabel: activeBranchLabel ?? this.activeBranchLabel,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      pinEnabled: pinEnabled ?? this.pinEnabled,
      biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
      mfaEnabled: mfaEnabled ?? this.mfaEnabled,
      pinLength: pinLength ?? this.pinLength,
      lastSyncLabel: lastSyncLabel ?? this.lastSyncLabel,
    );
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);
final authRepoProvider = Provider<AuthRepo>((ref) => MockAuthRepo());

class ActiveAccountNotifier extends Notifier<ActiveAccountState> {
  static const _themeKey = 'eurocloud.theme_mode';
  static const _langKey = 'eurocloud.language_code';
  static const _accountKey = 'eurocloud.active_account_id';
  static const _branchKey = 'eurocloud.active_branch';

  @override
  ActiveAccountState build() {
    final repo = ref.watch(authRepoProvider);
    final prefs = ref.watch(sharedPreferencesProvider);
    final profile = repo.getActiveProfile();

    if (prefs == null) {
      return ActiveAccountState(profile: profile);
    }

    final savedTheme = prefs.getString(_themeKey);
    final themeMode = switch (savedTheme) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };

    return ActiveAccountState(
      profile: profile,
      themeMode: themeMode,
      language: AppLanguage.fromCode(prefs.getString(_langKey)),
      activeAccountId: prefs.getString(_accountKey) ?? 'rohin-main',
      activeBranchLabel: prefs.getString(_branchKey) ?? AppConfig.defaultBranch,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await ref.read(sharedPreferencesProvider)?.setString(_themeKey, mode.name);
  }

  Future<void> toggleLightDark() async {
    final next = state.themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setThemeMode(next);
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = state.copyWith(language: language);
    await ref
        .read(sharedPreferencesProvider)
        ?.setString(_langKey, language.locale.languageCode);
  }

  Future<void> selectAccount(SavedAccount account) async {
    state = state.copyWith(
      activeAccountId: account.id,
      activeBranchLabel: account.defaultBranch,
    );
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.setString(_accountKey, account.id);
    await prefs?.setString(_branchKey, account.defaultBranch);
  }

  void removeSavedAccount(String accountId) {
    if (state.savedAccounts.length <= 1 || accountId == state.activeAccountId) {
      return;
    }
    state = state.copyWith(
      savedAccounts: state.savedAccounts
          .where((a) => a.id != accountId)
          .toList(),
    );
  }

  Future<void> addAndActivateAccount(SavedAccount account) async {
    final existing = state.savedAccounts.where((a) => a.id != account.id);
    state = state.copyWith(
      savedAccounts: [...existing, account],
      activeAccountId: account.id,
      activeBranchLabel: account.defaultBranch,
    );
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.setString(_accountKey, account.id);
    await prefs?.setString(_branchKey, account.defaultBranch);
  }

  Future<void> setBranchLabel(String branchLabel) async {
    state = state.copyWith(activeBranchLabel: branchLabel);
    await ref
        .read(sharedPreferencesProvider)
        ?.setString(_branchKey, branchLabel);
  }

  void setPinEnabled(bool enabled) =>
      state = state.copyWith(pinEnabled: enabled);

  void setBiometricsEnabled(bool enabled) =>
      state = state.copyWith(biometricsEnabled: enabled);

  void setMfaEnabled(bool enabled) =>
      state = state.copyWith(mfaEnabled: enabled);

  void markCloudSynced() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    state = state.copyWith(lastSyncLabel: 'Synced • $hh:$mm');
  }

  void togglePinLength() {
    state = state.copyWith(pinLength: state.pinLength == 6 ? 4 : 6);
  }

  Future<void> updateProfile(UserProfile profile) async {
    final updated = await ref.read(authRepoProvider).updateProfile(profile);
    state = state.copyWith(profile: updated);
  }

  void unlockSession() => state = state.copyWith(isUnlocked: true);
  void lockSession() => state = state.copyWith(isUnlocked: false);
}

final activeAccountProvider =
    NotifierProvider<ActiveAccountNotifier, ActiveAccountState>(
      ActiveAccountNotifier.new,
    );
